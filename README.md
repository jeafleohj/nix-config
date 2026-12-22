# nix-config

Personal Nix configuration for macOS, Ubuntu, and Arch Linux.

## Profiles

| Profile | Platform | Configuration |
| --- | --- | --- |
| `oneiros` | macOS on Apple Silicon | nix-darwin, Home Manager, and Homebrew |
| `eris` | Ubuntu on x86-64 | Home Manager |
| `hypnos` | Arch Linux on x86-64 | Home Manager |

Profile names are independent of system hostnames. To build a specific profile, run `just -g build oneiros`,
`just -g build eris`, or `just -g build hypnos`.

## Add a profile

Copy a directory under [hosts](hosts) to `hosts/<name>/` and edit its `default.nix`.
Set `system`, `user`, `homeDir`, and `usePersonalSecrets`. Add new files to Git so the flake can see them.
The directory name selects the Home Manager profile. Systems ending in `-darwin` also get a nix-darwin
configuration. Set `userIsAdmin = true;` explicitly for an administrator on macOS.

Use `homeModules = [ ./packages.nix ];` for optional Home Manager modules and `darwinModules` for
macOS system modules. Run `just -g build <name>` to select the new profile. CI discovers profiles automatically.
For a new architecture, add its runner mapping to `.github/workflows/nix-build.yml`.

## First switch

Install [Nix](https://nix.dev/install-nix.html) and enable `nix-command` and `flakes` in `~/.config/nix/nix.conf`.
Use the account and home directory configured for your profile in [`hosts/`](hosts).
Run this from `~/nix-config` in an interactive terminal. On macOS, activation requires administrator access.

```sh
nix run --inputs-from . nixpkgs#just -- -f artefacts/just/justfile switch
```

On first use, select a profile interactively or pass its name after `switch`. Activation writes the
logical profile name to `$XDG_CONFIG_HOME/nix-config/host` (normally `~/.config/nix-config/host`).
After activation, open a new terminal and run `just -g hosts` to see the active profile.

Both build and switch prefer an explicit argument, then the `target` environment variable, then
the active profile. Without any of these, an interactive terminal prompts for a selection.
Switch checks the system and username and asks before applying the build.

Use `just -g build` to preview package changes and `just -g switch` to apply them.

## Maintenance

- `just -g expire-generations` keeps the 10 newest generations and the active one, then collects unused store paths
  after confirmation. It targets nix-darwin on macOS and Home Manager on Linux.
- `just -g gc` removes older generations from the profiles it finds, including rollback versions kept by
  `expire-generations`, and collects unused store paths.
