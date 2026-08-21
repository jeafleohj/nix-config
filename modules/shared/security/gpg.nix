{
  config,
  pkgs,
  lib,
  homeDir,
  ...
}:

let

  isDarwin = pkgs.stdenv.hostPlatform.isDarwin;
  gpgPrivateKey = ../../../secrets/gpg/private-key.asc.sops;
in
{

  programs.gpg.enable = true;

  services.gpg-agent = {
    enable = true;
    pinentry.package = if isDarwin then pkgs.pinentry_mac else pkgs.pinentry;
    extraConfig = ''
      default-cache-ttl 300
      max-cache-ttl 1800
      no-allow-external-cache
    '';
  };

  home.activation.importGpgKey = lib.hm.dag.entryAfter [ "sops-nix" "setupLaunchAgents" ] ''
    export SOPS_AGE_KEY_FILE=${config.sops.age.keyFile}
    ${pkgs.sops}/bin/sops -d ${gpgPrivateKey} \
      | ${pkgs.gnupg}/bin/gpg --batch --import > /dev/null 2>&1
  '';
}
