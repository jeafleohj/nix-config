# List profiles and mark the active Home Manager identity
[group('nix')]
hosts: (run_nh 'hosts')

# Build an explicit profile, the active profile, or choose interactively
[group('nix')]
build profile='': (run_nh 'build' profile)

# Build, show the package diff, and ask before activating
[group('nix')]
switch profile='': (run_nh 'switch' profile)

[positional-arguments]
[private]
run_nh action profile='':
    #!/usr/bin/env bash
    set -euo pipefail
    action="$1"
    profile="${2:-${target:-}}"
    host_file="${XDG_CONFIG_HOME:-$HOME/.config}/nix-config/host"
    active=""
    if [[ -s "$host_file" ]]; then
      active="$(<"$host_file")"
    fi
    profile="${profile:-$active}"

    catalog="$(nix eval --raw --no-update-lock-file .#homeConfigurations --apply '
      profiles: builtins.concatStringsSep "\n" (builtins.attrValues (builtins.mapAttrs
        (name: host: name + "\t" + host.pkgs.stdenv.hostPlatform.system + "\t" + host.config.home.username)
        profiles))
    ')"
    [[ -n "$catalog" ]] || { echo "No profiles discovered" >&2; exit 1; }
    choices=()
    while IFS=$'\t' read -r name system user; do
      choices+=("$name  $system  $user")
      if [[ "$action" == hosts ]]; then
        marker=""
        if [[ "$name" == "$active" ]]; then marker=" (active)"; fi
        printf '%-18s %-18s %s%s\n' "$name" "$system" "$user" "$marker"
      fi
    done <<< "$catalog"
    if [[ "$action" == hosts ]]; then exit 0; fi

    if [[ -z "$profile" ]]; then
      if [[ ! -t 0 ]]; then
        echo "No active profile. Pass a profile explicitly or set target." >&2
        exit 1
      fi
      PS3='Choose a profile (Ctrl-D to cancel): '
      select entry in "${choices[@]}"; do
        if [[ -n "$entry" ]]; then
          profile="${entry%% *}"
          break
        fi
        echo 'Choose a number from the list.' >&2
      done
      [[ -n "$profile" ]] || exit 0
    fi

    build_system=""
    while IFS=$'\t' read -r name system user; do
      if [[ "$name" == "$profile" ]]; then
        build_system="$system"
        build_user="$user"
        break
      fi
    done <<< "$catalog"
    if [[ -z "$build_system" ]]; then
      echo "Unknown profile '$profile'. Run the hosts recipe to list profiles." >&2
      exit 1
    fi
    local_system="$(nix config show system)"
    if [[ "$action" != build ]]; then
      if [[ "$build_system" != "$local_system" || "$build_user" != "$(id -un)" ]]; then
        echo "Profile $profile requires $build_user on $build_system." >&2
        exit 1
      fi
      [[ -t 0 ]] || { echo "Switch requires an interactive terminal" >&2; exit 1; }
    elif [[ "$build_system" != "$local_system" ]]; then
      printf 'Target %s uses %s. Uncached outputs require a compatible Nix builder (local system: %s).\n' \
        "$profile" "$build_system" "$local_system" >&2
    fi

    platform="${build_system##*-}"
    if [[ "$action" == bootstrap ]]; then
      [[ "$platform" == darwin ]] || exit 1
      read -r -p "Bootstrap $profile? [y/N] " answer || answer=
      case "$answer" in
        [yY]|[yY][eE][sS])
          exec sudo -H nix --extra-experimental-features nix-command --extra-experimental-features flakes \
            run nix-darwin -- switch --flake ".#$profile"
          ;;
        *) exit 0 ;;
      esac
    fi
    case "$platform" in
      Darwin|darwin)
        nh_platform=darwin
        configuration=(-H "$profile")
        build_attribute=config.system.build.toplevel
        ;;
      Linux|linux)
        nh_platform=home
        configuration=(-c "$profile")
        build_attribute=config.home.activationPackage
        ;;
      *) echo "Unsupported build platform: $platform" >&2; exit 1 ;;
    esac
    nh_command=(nix run --no-update-lock-file --inputs-from . nixpkgs#nh -- "$nh_platform")
    build_args=(build . "${configuration[@]}" --no-update-lock-file)
    export NH_ASK=false

    if [[ "$action" == build && -n "${GITHUB_ACTIONS:-}" ]]; then
      exec "${nh_command[@]}" "${build_args[@]}"
    fi
    build_dir="$(mktemp -d)"
    trap 'rm -rf -- "$build_dir"' EXIT
    result="$build_dir/result"
    "${nh_command[@]}" "${build_args[@]}" --out-link "$result"

    # Collect the exact reviewed build even when activation is declined.
    if [[ -z "${GITHUB_ACTIONS:-}" ]]; then
      if ! python3 infrastructure/nix-cache/publish.py enqueue-profile "$result"; then
        echo "Warning: cache queue collection failed. Continuing without publishing." >&2
      fi
    fi
    if [[ "$action" == build ]]; then exit 0; fi

    read -r -p 'Apply the config? [y/N] ' answer || answer=
    case "$answer" in
      [yY]|[yY][eE][sS])
        # nh darwin requires a configuration attribute even for a prebuilt system.
        reviewed_result="$(readlink "$result")"
        NH_REVIEWED_RESULT="$reviewed_result" "${nh_command[@]}" switch \
          --expr "{ $build_attribute = builtins.storePath (builtins.getEnv \"NH_REVIEWED_RESULT\"); }" \
          --impure --diff never --no-update-lock-file
        ;;
      *) echo 'Switch cancelled.' ;;
    esac

# List generations (system on macOS, HM on Linux)
[group('generations')]
generations:
    @just -g run_by_os \
      'sudo -H nix run nix-darwin -- --list-generations' \
      'nix run home-manager/master -- generations'

# Roll back one generation
[group('nix')]
rollback:
    @just -g run_by_os \
      'sudo -H nix run nix-darwin -- --rollback' \
      'nix run home-manager/master -- switch --rollback'

# Collect garbage (purge old generations from the store)
[group('nix')]
gc:
    @just -g run_by_os \
      'sudo -H nix-collect-garbage -d' \
      'sudo -H nix-collect-garbage -d'

generation_limit := '10'

# Keep the newest nix-darwin generations
[group('generations')]
[macos]
expire-generations:
    #!/usr/bin/env bash
    set -euo pipefail

    profile=/nix/var/nix/profiles/system
    if [[ ! -L "$profile" ]]; then
      echo "No generation profile found at $profile" >&2
      exit 1
    fi

    nh_package="$(nix build --no-link --print-out-paths \
      --no-update-lock-file --inputs-from . nixpkgs#nh)"
    # Nix uses /usr/sbin/lsof to find open store paths during garbage collection.
    exec sudo -H /usr/bin/env PATH=/nix/var/nix/profiles/default/bin:/usr/bin:/bin:/usr/sbin \
      "$nh_package/bin/nh" clean profile "$profile" --keep {{ generation_limit }} --ask

# Keep the newest Home Manager generations
[group('generations')]
[linux]
expire-generations:
    #!/usr/bin/env bash
    set -euo pipefail

    profile="${XDG_STATE_HOME:-$HOME/.local/state}/nix/profiles/home-manager"
    if [[ ! -L "$profile" ]]; then
      profile="${NIX_STATE_DIR:-/nix/var/nix}/profiles/per-user/${USER:-$(id -un)}/home-manager"
    fi
    if [[ ! -L "$profile" ]]; then
      echo "No generation profile found at $profile" >&2
      exit 1
    fi

    exec nix run --no-update-lock-file --inputs-from . nixpkgs#nh -- \
      clean profile "$profile" --keep {{ generation_limit }} --ask

[linux]
[macos]
alias expire-gens := expire-generations

# Update flake inputs (nixpkgs, home-manager, etc.)
[group('nix')]
update:
    #!/usr/bin/env bash
    set -euo pipefail
    ulimit -n 4096
    echo "Updating flake inputs..."
    nix flake update

# Update flake input homebrew-cask
[group('nix')]
[macos]
update-cask:
    nix flake update homebrew-cask
    nix flake update homebrew-core

# Pass-through to Home Manager (usage: just hm news)
[group('nix')]
hm *ARGS:
    nix run home-manager/master -- {{ ARGS }}

# Bootstrap nix-darwin on macOS
[macos]
[private]
darwin-bootstrap profile='': (run_nh 'bootstrap' profile)
