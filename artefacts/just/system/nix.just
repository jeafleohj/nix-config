# Apply config via flake (nix-darwin on macOS, HM on Linux)
[group('nix')]
switch:
    @just -g run_by_os \
      'target="${target:-darwin}"; sudo -H nix run nix-darwin -- switch --flake ".#${target}"' \
      'target="${target:-linux}"; nix run home-manager/master -- switch --flake ".#${target}"'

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

# Expire HM generations (Linux only)
[group('generations')]
expire-gens:
    @just -g run_by_os \
      'echo "expire-generations is Linux-only. Use just gc on macOS." >&2; exit 0' \
      'nix run home-manager/master -- expire-generations "-10 days"'

# Alias for expire-gens
[group('generations')]
expire-generations:
    @just -g expire-gens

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
darwin-bootstrap:
    sudo -H nix \
        --extra-experimental-features nix-command \
        --extra-experimental-features flakes \
        run nix-darwin -- switch --flake .#darwin
