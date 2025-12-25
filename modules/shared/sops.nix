{
  pkgs,
  lib,
  homeDir,
  inputs,
  ...
}:
let
  isDarwin = pkgs.stdenv.isDarwin;
  # Preferred new location/name for the dotenv secret (encrypted with SOPS)
  envSecret = ../../secrets/env/private.env.sops;
  # Optional EDN secret (encrypted with SOPS)
  ednSecret = ../../secrets/env/myapp.edn.sops;
  # Legacy location still supported for now
  legacyEnv = ../../secrets/myapp.env;
  # Resolve to whichever exists so switch doesn't break
  sopsEnv = if builtins.pathExists envSecret then envSecret else legacyEnv;
  # Optional SSH private key for GitHub (encrypted with SOPS)
  sshGithubKey = ../../secrets/ssh/github_id_ed25519.sops;
  haveEnv = builtins.pathExists sopsEnv;
  haveEdn = builtins.pathExists ednSecret;
  haveSsh = builtins.pathExists sshGithubKey;
in
{

  imports = lib.optionals (builtins.hasAttr "sops-nix" inputs) [
    inputs.sops-nix.homeManagerModules.sops
  ];

  home.sessionVariables = lib.optionalAttrs isDarwin {
    SOPS_AGE_KEY_FILE = "${homeDir}/.config/sops/age/keys.txt";
  };

  # sops-nix: use age keyfile (no SSH plugin). Activate if any secret exists.
  # NOTE: If launchctl ever complains about org.nix-community.home.sops-nix missing,
  # run `install -Dm444 /nix/store/<hash>-home-manager-generation/LaunchAgents/org.nix-community.home.sops-nix.plist "$HOME/Library/LaunchAgents/org.nix-community.home.sops-nix.plist"`
  # and bootstrap it once with launchctl before re-running `home-manager switch`.
  # $ GEN=$(readlink -f ~/.local/state/nix/profiles/home-manager)
  #   install -Dm444 "$GEN/LaunchAgents/org.nix-community.home.sops-nix.plist" \
  #     "$HOME/Library/LaunchAgents/org.nix-community.home.sops-nix.plist"
  sops = lib.mkIf (haveEnv || haveEdn || haveSsh) {
    age.keyFile = "${homeDir}/.config/sops/age/keys.txt";
    environment.SOPS_AGE_KEY_FILE = "${homeDir}/.config/sops/age/keys.txt";
    secrets = lib.mkMerge [
      (lib.optionalAttrs haveEnv {
        "myapp.env" = {
          sopsFile = sopsEnv;
          # Treat as .env (KEY=VALUE) file
          format = "dotenv";
          path = "${homeDir}/.config/secrets/myapp.env";
          mode = "0600";
        };
      })
      (lib.optionalAttrs haveEdn {
        "myapp.edn" = {
          sopsFile = ednSecret;
          format = "binary";
          path = "${homeDir}/.config/secrets/myapp.edn";
          mode = "0600";
        };
      })
      (lib.optionalAttrs haveSsh {
        "ssh/github_id_ed25519" = {
          sopsFile = sshGithubKey;
          format = "binary";
          path = "${homeDir}/.ssh/id_ed25519_github";
          mode = "0600";
        };
      })
    ];
  };
}
