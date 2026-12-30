#!/usr/bin/env bash
set -euo pipefail

usage() {
  echo "Usage: just cache {build|test-local|check|enqueue} INSTALLABLE or pending or estimate [INSTALLABLE] or publish [--dry-run]" >&2
  exit 2
}

case "${1:-}:${2:-}" in
  estimate:|pending:|publish:|publish:--dry-run) exec python3 infrastructure/nix-cache/publish.py "$@" ;;
esac
[[ $# == 2 && -n $2 && $2 != -* ]] || usage
mode=$1
target=$2
case "$mode" in
  build|test-local) ;;
  estimate|enqueue|drop) exec python3 infrastructure/nix-cache/publish.py "$mode" "$target" ;;
  check) : "${CACHE_URI:?Set CACHE_URI from the OpenTofu cache_uri output}" ;;
  *) usage ;;
esac

options=(--no-write-lock-file --no-link --print-out-paths)
if [[ $mode != test-local && -n ${CACHE_URI:-} ]]; then
  [[ $CACHE_URI =~ ^s3://[a-z0-9-]+\?region=[a-z0-9-]+$ ]] || {
    echo "Expected s3://BUCKET?region=REGION" >&2
    exit 2
  }
  dest=$CACHE_URI
  if [[ $mode == check ]]; then
    exec nix path-info --refresh --store "$dest" --eval-store auto --no-write-lock-file "$target"
  else
    : "${CACHE_PUBLIC_KEY:?Set the trusted cache public key}"
    options+=(--extra-substituters "$dest" --extra-trusted-public-keys "$CACHE_PUBLIC_KEY")
  fi
fi

out=$(nix build "${options[@]}" "$target")
[[ -n $out ]] || exit 1
paths=()
while IFS= read -r path; do paths+=("$path"); done <<< "$out"
nix path-info -Sh "${paths[@]}"
if [[ $mode == build ]]; then
  exec python3 infrastructure/nix-cache/publish.py enqueue "${paths[@]}"
fi
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
CACHE_KEY="$tmp/key"
nix key generate-secret --key-name test-cache-1 > "$CACHE_KEY"
dest="file://$tmp/cache"
upload="$dest?secret-key=$CACHE_KEY"
pub=$(nix key convert-secret-to-public < "$CACHE_KEY")
nix copy --to "$upload" "${paths[@]}"
nix store verify --store "$dest" --extra-trusted-public-keys "$pub" --sigs-needed 1 "${paths[@]}"
