{ inputs }:

final: prev:
let
  pinned = import inputs.nixpkgs-pinned {
    system = final.stdenv.hostPlatform.system;
    config.allowUnfree = true;
  };
in
{
  # Pull selected packages from the pinned snapshot when needed
  #
  # direnv = pinned.direnv;
}
