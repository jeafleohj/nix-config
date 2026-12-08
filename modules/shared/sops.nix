{
  pkgs,
  lib,
  homeDir,
  inputs,
  ...
}:
let
  isDarwin = pkgs.stdenv.hostPlatform.isDarwin;
  profileSecret = ../../secrets/info/profile.edn.sops;
  sshGithubKey = ../../secrets/ssh/github_id_ed25519.sops;
in
{

  imports = lib.optionals (builtins.hasAttr "sops-nix" inputs) [
    inputs.sops-nix.homeManagerModules.sops
  ];

  home.sessionVariables = lib.optionalAttrs isDarwin {
    SOPS_AGE_KEY_FILE = "${homeDir}/.config/sops/age/keys.txt";
  };

  sops.age.keyFile = "${homeDir}/.config/sops/age/keys.txt";

  sops.environment = {
    SOPS_AGE_KEY_FILE = "${homeDir}/.config/sops/age/keys.txt";
    # Workaround for sops-nix issue #890 (empty PATH on Darwin)
    PATH = lib.mkForce "/usr/bin:/bin:/usr/sbin:/sbin";
  };

  sops.secrets."profile.edn" = {
    # Let activation distinguish a newly decrypted profile from the previous one.
    name = "profile-${builtins.hashFile "sha256" profileSecret}.edn";
    sopsFile = profileSecret;
    format = "binary";
    mode = "0600";
  };

  sops.secrets."github_id_ed25519" = {
    sopsFile = sshGithubKey;
    format = "binary";
    path = "${homeDir}/.ssh/id_ed25519_github";
    mode = "0600";
  };
}
