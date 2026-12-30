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

## Use the cache recipes

Run from the checkout at `~/nix-config`. Pass one Nix installable, such as a
flake attribute, a store path or a result symlink. Quote flake references.

```sh
just -f artefacts/just/justfile cache build 'nixpkgs#hello'
just -f artefacts/just/justfile cache test-local 'nixpkgs#hello'
just -f artefacts/just/justfile cache test-local ./result
```

Use the last example only with an existing result link. The build command
prints output paths and sizes, then queues local outputs without creating
a result link. Use Python 3.9+ and Nix with flakes and the nix-command feature.
Test-local signs and copies the runtime closure to a disposable file cache,
verifies the roots and removes the temporary cache and key. It ignores
CACHE_URI. Both commands can use the usual Nix substituters.

For the original pgAdmin test on x86_64 Linux, use the eris package with
its pinned dependencies and overlays. This does not activate Home Manager.

```sh
target='.#homeConfigurations.eris.pkgs.pgadmin4-desktopmode'
just -f artefacts/just/justfile cache test-local "$target"
```

## Review the local queue

```sh
just -f artefacts/just/justfile cache build "$target"
just -f artefacts/just/justfile cache enqueue ./result
just -f artefacts/just/justfile cache pending
just -f artefacts/just/justfile cache publish --dry-run
```

Local `just build` and `just switch` automatically collect packages after
a successful build, before any activation prompt. Collection follows the
built Home Manager and system package environments and their dependencies.
It skips unrelated generation files and warns if neither environment is present. Declining activation keeps
the queue entries. Collection failures warn without stopping the build
or switch. GitHub Actions skips automatic collection. Publishing always
requires a separate explicit command.

For individual packages use cache build or enqueue an existing output. Both
walk runtime references and select paths with a deriver that Nix marks
`ultimate` (locally built), including earlier local builds. They skip
substituted paths and common host configuration outputs. The exact names
in `GENERATED` include Darwin helpers and manuals, Home Manager reference
documentation and unversioned brew, fonts and patches outputs. The filter
cannot detect secrets. Review the whole queue before signing.
Direct Nix commands do not trigger automatic collection. Test-local only
exercises a temporary cache.

The per-user SQLite queue lives at
`${XDG_STATE_HOME:-~/.local/state}/nix-cache/queue.sqlite`. It deduplicates
store paths and does not keep them alive during Nix garbage collection.
Rebuild removed paths or use `just -f artefacts/just/justfile cache drop STORE_PATH`
to forget one entry without deleting any package.

Dry-run leaves the queue intact and uploads nothing. Without CACHE_URI it
checks only cache.nixos.org. With CACHE_URI it also reads private metadata
via the AWS CLI publisher profile. Totals are uncompressed NAR bytes, not
S3 billing estimates. Cache hits use exact store path metadata. A network
or permission failure stops the operation instead of assuming a miss.

Run `python3 -B infrastructure/nix-cache/test_publish.py` for the local
two-cache test with small Nix derivations. No AWS account is needed.

## Estimate compressed storage before provisioning

From the repository root, use `just cache estimate` to measure every eligible
entry in the pending queue. To isolate pgAdmin on the eris Linux laptop,
build it first if it is missing from the store.

```sh
target='.#homeConfigurations.eris.pkgs.pgadmin4-desktopmode'
just cache build "$target"
just cache estimate "$target"
```

The optional target can also be a store path or result symlink. This mode
uses a temporary in-memory queue for that output and its runtime dependencies.
Neither estimate mode changes pending entries. The build step does queue
locally built packages.

The estimate checks cache.nixos.org over HTTPS and assumes an empty private
cache. It ignores CACHE_URI and CACHE_KEY and makes no AWS calls. Nix signs
with a disposable key and compresses eligible outputs one at a time in a
temporary directory. Large outputs may take several minutes. Each output
shows the additional bytes it contributes. Shared archives count once.
The total includes signed narinfo files and nix-cache-info. Blocked paths,
older object versions, transfer and request costs are excluded.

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

With AWS CLI v2 installed, use the actual cache_uri output.

```sh
export CACHE_URI='s3://example-123456789012-nix-cache?region=us-east-1'
just -f artefacts/just/justfile cache publish --dry-run
just -f artefacts/just/justfile cache publish
```

Publish processes the entire current queue, rechecking availability. It
skips upstream and private hits. Nix stages and signs each missing output
using existing dependency metadata. Only the new archive and its narinfo
are uploaded, in that order, plus nix-cache-info on first use. Readers
must keep cache.nixos.org enabled to resolve the remaining dependencies.
A missing or unapproved dependency leaves the affected package queued
and prints the blocking path. Independent packages continue. Enqueue or
rebuild the dependency if appropriate, then retry. A real publish removes
successful entries, cache hits and old entries matching `GENERATED`.
Dry runs retain every entry. Lookup, integrity and upload errors still
stop the run. Publishing is disabled in GitHub Actions.

CI still needs the public key, S3 credentials and cache URI configured.
Reuse requires matching Linux store paths, including the same overlays
and pinned inputs.

## Read after provisioning

Use read credentials available to the Nix process (and daemon for builds).
Set CACHE_URI as above and CACHE_PUBLIC_KEY to the publisher's public key.
On multi-user installations the administrator may need to configure the
substituter and trusted public key in the daemon configuration.

```sh
just -f artefacts/just/justfile cache check "$target"
just -f artefacts/just/justfile cache build "$target"
```

Check queries cache metadata without building. A failed query can also
indicate an authentication or network error. Build adds the private cache
to existing substituters and can build missing outputs locally. Neither
command uploads anything.
