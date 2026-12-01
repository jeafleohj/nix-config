{
  config,
  pkgs,
  lib,
  usePersonalSecrets,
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
    pinentry.package = if isDarwin then pkgs.pinentry_mac else pkgs.pinentry-curses;
    extraConfig = ''
      default-cache-ttl 7200   # 2 hours without using the key
      max-cache-ttl 14400      # 4 hours max in total
      no-allow-external-cache
    '';
  };

  home.activation = lib.mkIf usePersonalSecrets {
    importGpgKey = lib.hm.dag.entryAfter [ "sops-nix" "setupLaunchAgents" ] ''
      export SOPS_AGE_KEY_FILE=${config.sops.age.keyFile}
      ${pkgs.sops}/bin/sops -d ${gpgPrivateKey} \
        | ${pkgs.gnupg}/bin/gpg --batch --import > /dev/null 2>&1
    '';
  };
}
