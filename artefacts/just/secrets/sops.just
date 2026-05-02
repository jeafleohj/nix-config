[group('secrets')]
secrets-init:
    @bb -cp . -m scripts.secrets init

# Encrypt the working secret in-place using SOPS
[group('secrets')]
secrets-encrypt:
    @bb -cp . -m scripts.secrets encrypt

# Show whether the secret looks encrypted
[group('secrets')]
secrets-status:
    @bb -cp . -m scripts.secrets status

# Decrypt to stdout (do not write to disk). Useful for quick checks.
[group('secrets')]
secrets-decrypt:
    bb -cp . -m scripts.secrets decrypt | sed -n '1,50p'

# Show your age public recipient derived from your keyfile
[group('secrets')]
secrets-key:
    bb -cp . -m scripts.secrets key

# Edit the profile EDN secret in-place (opens $EDITOR via sops)
[group('secrets')]
secrets-edit:
    bb -cp . -m scripts.secrets edit

# Apply HM, which will materialize ~/.config/secrets/info.edn if the encrypted file exists
[group('secrets')]
secrets-apply:
    bb -cp . -m scripts.secrets apply

# Encrypt a binary file with SOPS (usage: just encrypt-binary /tmp/src /path/in/secrets/output.sops)
[group('secrets')]
encrypt-binary SRC DST:
    mkdir -p "$(dirname {{ DST }})"
    SOPS_CONFIG=secrets/.sops.yaml SOPS_AGE_KEY_FILE="$HOME/.config/sops/age/keys.txt" \
      sops -e --input-type binary --output-type binary {{ SRC }} > {{ DST }}

# Update SOPS recipients for every encrypted secret
[group('secrets')]
[working-directory(x"./secrets")]
secrets-update-keys:
    #!/usr/bin/env zsh
    for file in **/*.sops; do
        sops updatekeys --input-type binary -y "$file"
    done
