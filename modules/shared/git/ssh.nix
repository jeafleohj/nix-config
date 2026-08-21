{ pkgs, lib, ... }:

let
  isDarwin = pkgs.stdenv.hostPlatform.isDarwin;
in
{
  programs.ssh = {
    enable = true;
    # Silence deprecation warning by managing defaults ourselves
    enableDefaultConfig = false;

    settings = {
      # Optional: set minimal defaults for all hosts (especially on macOS)
      "*" = lib.optionalAttrs isDarwin {
        UseKeychain = "yes";
        AddKeysToAgent = "yes";
      };

      "github.com" = {
        hostname = "github.com";
        user = "git";
        identityFile = "~/.ssh/id_ed25519_github";
        identitiesOnly = true;
      }
      // lib.optionalAttrs isDarwin {
        UseKeychain = "yes";
        AddKeysToAgent = "yes";
      };
    };
  };

}
