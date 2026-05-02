{ pkgs, lib, ... }:

let
  isDarwin = pkgs.stdenv.isDarwin;
in
{
  programs.ssh = {
    enable = true;
    # Silence deprecation warning by managing defaults ourselves
    enableDefaultConfig = false;
    # Optional: set minimal defaults for all hosts (especially on macOS)
    matchBlocks."*" = lib.optionalAttrs isDarwin {
      extraOptions = {
        UseKeychain = "yes";
        AddKeysToAgent = "yes";
      };
    };
    matchBlocks."github.com" = {
      hostname = "github.com";
      user = "git";
      identityFile = "~/.ssh/id_ed25519_github";
      identitiesOnly = true;
      extraOptions = lib.optionalAttrs isDarwin {
        UseKeychain = "yes";
        AddKeysToAgent = "yes";
      };
    };
  };

}
