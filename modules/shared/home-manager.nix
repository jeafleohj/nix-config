{
  config,
  pkgs,
  lib,
  user,
  homeDir,
  paths,
  ...
}:
let
  isDarwin = pkgs.stdenv.hostPlatform.isDarwin;
in
{
  imports = [
    ./packages.nix
    ./xdg.nix
    ./terminal
    ./editors
    ./shell.nix
    ./sops.nix
    ./dev
    ./git
    ./security
  ];

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
    # enableBashIntegration = true;
    enableZshIntegration = true;
  };

  programs.nh.enable = true;

  # home.activation = lib.mkMerge [
  #   {
  #     importGpgKey = lib.hm.dag.entryAfter [ "sops-nix" "setupLaunchAgents" ] ''
  #       SOPS_CONFIG=${sopsConfig} \
  #       SOPS_AGE_KEY_FILE="${homeDir}/.config/sops/age/keys.txt" \
  #       ${pkgs.sops}/bin/sops -d ${gpgPrivateKey} \
  #         | ${pkgs.gnupg}/bin/gpg --batch --import > /dev/null 2>&1
  #     '';
  #   }
  # ];
}
