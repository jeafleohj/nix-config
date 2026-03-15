{
  pkgs,
  lib,
  homeDir,
  inputs,
  ...
}:
let
  isDarwin = pkgs.stdenv.isDarwin;
  ednSecret = ../../secrets/env/myapp.edn.sops;
  # Optional SSH private key for GitHub (encrypted with SOPS)
  sshGithubKey = ../../secrets/ssh/github_id_ed25519.sops;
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

  sops = {
    age.keyFile = "${homeDir}/.config/sops/age/keys.txt";
    environment = {
      SOPS_AGE_KEY_FILE = "${homeDir}/.config/sops/age/keys.txt";
      # Workaround for sops-nix issue #890 (empty PATH on Darwin)
      PATH = lib.mkForce "/usr/bin:/bin:/usr/sbin:/sbin";
    };
    secrets = lib.mkMerge [
      (lib.optionalAttrs haveEdn {
        "myapp.edn" = {
          sopsFile = ednSecret;
          format = "binary";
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
