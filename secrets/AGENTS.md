# AGENTS.md

## Edit the profile

- From `~/nix-config`, use `just -g secrets-edit` to edit `secrets/info/profile.edn.sops`.
- Use `:git/name`, `:git/email`, and `:git/signing-key` for Git identity and signing key settings.
- Before staging the profile, run `just -g secrets-status` and confirm it reports `appears ENCRYPTED`.

## Recipients and recovery

- To change recipients, edit `secrets/.sops.yaml` and run `just -g secrets-update-keys` with a key that can already
  decrypt the files.
- Before activating `oneiros` or `hypnos` on a new machine, restore an authorized age key to `~/.config/sops/age/keys.txt`.
- If Git settings fail to apply during activation, check `~/.cache/home-manager/git-from-secrets.log`.
