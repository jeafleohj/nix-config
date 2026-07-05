{
  pkgs,
  lib,
  user,
  inputs ? { },
  ...
}:
let
  hasHomebrewInputs =
    builtins.hasAttr "homebrew-core" inputs
    && builtins.hasAttr "homebrew-cask" inputs
    && builtins.hasAttr "homebrew-bundle" inputs;
in
{
  nix-homebrew = lib.mkIf hasHomebrewInputs {
    enable = true;
    inherit user;
    autoMigrate = true;
    mutableTaps = false;
    taps = {
      "homebrew/homebrew-core" = inputs.homebrew-core;
      "homebrew/homebrew-cask" = inputs.homebrew-cask;
      "homebrew/homebrew-bundle" = inputs.homebrew-bundle;
    };
  };

  homebrew = {
    enable = true;
    casks = pkgs.callPackage ./casks.nix { };
    brews = [ "tree-sitter-cli" ];
    onActivation = {
      autoUpdate = true;
      cleanup = "zap";
      upgrade = true;
    };
    taps = [
      "homebrew/core"
      "homebrew/cask"
      "homebrew/bundle"
    ];
  };
}
