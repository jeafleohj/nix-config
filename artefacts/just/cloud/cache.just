# Build, test-local, check or publish a Nix installable
[group('cache')]
cache action target:
    @bash infrastructure/nix-cache/cache.sh {{quote(action)}} {{quote(target)}}
