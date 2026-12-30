# build, enqueue, check or test-local TARGET | pending | estimate [TARGET] | publish [--dry-run]
[group('cache')]
cache action target='':
    @bash infrastructure/nix-cache/cache.sh {{quote(action)}} {{quote(target)}}
