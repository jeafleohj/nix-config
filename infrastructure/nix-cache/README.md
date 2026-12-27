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
state and GitHub. Configure readers with its public key. With S3 support in
Nix, publish a selected package after reviewing its dependency closure.

```sh
cache_uri="$(tofu output -raw cache_uri)"
nix path-info -r "$package_path"
nix store sign --key-file "$signing_key" "$package_path"
nix copy --to "${cache_uri}&profile=nix-cache-publisher" "$package_path"
```

Use absolute paths for the package store path and private key. Signing may
require local store privileges. The copy includes dependencies, so sign any
other locally built dependencies you trust and check for private data first.
CI can reuse an output only when its store path matches. Build Linux packages
such as pgAdmin on a compatible Linux builder, even when publishing from macOS.
