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

## First switch

Install [Nix](https://nix.dev/install-nix.html) and enable `nix-command` and `flakes` in `~/.config/nix/nix.conf`.
Use the account and home directory configured for your profile in [`flake.nix`](flake.nix).
Run this from `~/nix-config` in an interactive terminal. On macOS, activation requires administrator access.

```sh
nix run --inputs-from . nixpkgs#just -- -f artefacts/just/justfile switch
```

After activation, open a new terminal.
Use `just -g build` to preview package changes and `just -g switch` to apply them.

## Maintenance

- `just -g expire-generations` keeps the 10 newest generations and the active one, then collects unused store paths
  after confirmation. It targets nix-darwin on macOS and Home Manager on Linux.
- `just -g gc` removes older generations from the profiles it finds, including rollback versions kept by
  `expire-generations`, and collects unused store paths.
