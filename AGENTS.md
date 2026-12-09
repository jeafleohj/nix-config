# AGENTS.md

## Repository layout

- `flake.nix` defines `darwin`, `ubuntu-work`, and `arch`. Use the checkout as the source of truth.
- `modules/shared/` contains shared Home Manager settings and packages.
  `modules/darwin/` contains macOS-specific settings.
- `artefacts/just/` contains the Just recipes.

## Build and verification

- Build the affected profile from the checkout after changing Nix configuration. For macOS, run
  `just -f artefacts/just/justfile build darwin` from `~/nix-config`. It uses the pinned `nh` to show the package diff.
  Building uncached `x86_64-linux` derivations from macOS requires a compatible builder.
- Run `switch` or a recipe that activates the configuration only when the user explicitly asks for activation.
  On macOS, activation also runs Homebrew and Home Manager hooks.
- Run `bb test` when changing the Babashka secrets tasks or Git activation script. Report any affected profile you
  could not build or verify.

## Git and SOPS

- For Git secrets changes, read [the secrets instructions](secrets/AGENTS.md) and verify implementation details
  against the current source.
- Parse the SOPS profile as EDN and use absolute Nix store paths for binaries in activation scripts.
- Preserve compatibility with legacy Git identity keys. OpenPGP commit signing remains enabled regardless of legacy
  signing flags. Keep the GitHub SSH key separate from the EDN profile.
- Keep the Just recipes for the EDN profile delegating to the `bb secrets:*` tasks.
