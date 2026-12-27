#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../.."
target='.#homeConfigurations.eris.pkgs.pgadmin4-desktopmode'
mode=${1:-build}
case "$mode" in
  build|test-local) ;;
  publish)
    : "${CACHE_URI:?Use the cache_uri output from OpenTofu}"
    : "${CACHE_KEY:?Set the absolute path to the private signing key}"
    [[ $CACHE_URI =~ ^s3://[a-z0-9-]+\?region=[a-z0-9-]+$ && $CACHE_KEY =~ ^/[a-zA-Z0-9_./-]+$ && -f $CACHE_KEY ]] || exit 1
    ;;
  *) echo "Usage: $0 [build|test-local|publish]" >&2; exit 2 ;;
esac

out=$(nix build --no-write-lock-file --no-link --print-out-paths "$target")
paths=()
while IFS= read -r path; do paths+=("$path"); done <<< "$out"
nix path-info -Sh "${paths[@]}"
[[ $mode != build ]] || exit 0
if [[ $mode == test-local ]]; then
  tmp=$(mktemp -d)
  trap 'rm -rf "$tmp"' EXIT
  CACHE_KEY="$tmp/key"
  nix key generate-secret --key-name test-cache-1 > "$CACHE_KEY"
  dest="file://$tmp/cache"
  upload="$dest?secret-key=$CACHE_KEY"
else
  dest="$CACHE_URI&profile=nix-cache-publisher"
  upload="$dest&secret-key=$CACHE_KEY"
fi
pub=$(nix key convert-secret-to-public < "$CACHE_KEY")
nix copy --to "$upload" "${paths[@]}"
nix store verify --store "$dest" --extra-trusted-public-keys "$pub" --sigs-needed 1 "${paths[@]}"
