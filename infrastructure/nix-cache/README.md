# Private Nix binary cache

## Validate locally

From the repository root, enter a shell with the pinned OpenTofu package.

```sh
nix shell --inputs-from . nixpkgs#opentofu
cd infrastructure/nix-cache
tofu init -backend=false -lockfile=readonly
tofu fmt -check -recursive
tofu validate
tofu test
```

Initialization downloads the provider. The tests use a mock AWS provider and
plan only. They require no AWS credentials.

## Before deployment

Create an ignored `terraform.tfvars` using your own values.

```hcl
account_id              = "123456789012"
bucket_name             = "example-123456789012-nix-cache"
region                  = "us-east-1"
publisher_principal_arn = "arn:aws:iam::123456789012:role/LocalDeveloper"
```

Choose a globally unique bucket name and an existing same-account principal
used only by trusted local developers. Keep local state and plans private.
The bucket keeps current objects indefinitely. Overwritten versions expire
after seven days. Incomplete multipart uploads are aborted after one day.

By default the account must already have a GitHub OIDC provider with
`sts.amazonaws.com` as an audience. Set `create_github_provider = true`
only if the provider is absent. Keep that setting once OpenTofu manages it.

## GitHub Actions

The reader can list the bucket, get its location and download objects.
The trust policy matches this repository's immutable GitHub subject prefix
and the master branch. A manual dispatch on master qualifies. Ordinary
pull request jobs do not. The workflow still needs to request `id-token: write`,
assume `github_reader_role_arn` and configure Nix to use `cache_uri`.

For reviewed PRs, first protect the GitHub environment `nix-cache-read` with
required reviewers and prevent self-review. Then enable `allow_reviewed_prs`
and assign the environment to the job. The environment replaces the branch
in the OIDC subject. Review all code in the job before approval because it
can read private cache contents.

## Local publishing after deployment

Use a local AWS profile with temporary credentials for the trusted principal.
Allow it to assume the publisher role. Add a profile in `~/.aws/config`
using the actual `local_publisher_role_arn` output.

```ini
[profile nix-cache-publisher]
source_profile = developer
role_arn = arn:aws:iam::123456789012:role/nix-config-cache-publisher
```

The publisher can read and upload objects, including replacements, without
delete permissions. Keep the Nix signing key outside the repository, OpenTofu
state and GitHub. Configure readers with its public key.

## Test on the x86_64 Linux laptop

From the repository root with Nix flakes enabled, run these separately.

```sh
bash infrastructure/nix-cache/pgadmin.sh build
bash infrastructure/nix-cache/pgadmin.sh test-local
```

The first command builds or substitutes the exact eris package and prints
its uncompressed closure size. The second copies the full runtime closure
to a temporary local binary cache, verifies the root signature and contents,
then removes the test cache and disposable key. Allow extra disk space.
Neither command needs AWS or activates Home Manager.

## Publish only after provisioning

With an S3-enabled Nix, configure the publisher profile above on the laptop.
Replace developer with your actual source profile. For AWS SSO, refresh
that profile with `aws sso login --profile developer`. Confirm the publisher
identity with `aws sts get-caller-identity --profile nix-cache-publisher`.

Generate the key once on the trusted laptop. Back it up securely. Share
only the public key printed by the last command with cache readers.

```sh
export CACHE_KEY="$HOME/.config/nix/nix-cache-1.sec"
mkdir -p "$HOME/.config/nix"
(umask 077; set -C; nix key generate-secret --key-name nix-cache-1 > "$CACHE_KEY")
nix key convert-secret-to-public < "$CACHE_KEY"
```

Review the closure before publishing. Nix requires referenced paths in the
destination, so this uploads and signs the full missing runtime closure,
including dependencies also available from cache.nixos.org. Storage and
verification downloads can incur charges. Use the actual cache_uri output.

```sh
export CACHE_URI='s3://example-123456789012-nix-cache?region=us-east-1'
bash infrastructure/nix-cache/pgadmin.sh publish
```

The script verifies the root paths against the signing public key.
CI still needs the public key, S3 credentials and cache URI configured.
Reuse requires matching Linux store paths, including the same overlays
and pinned inputs.
