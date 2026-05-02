{
  config,
  pkgs,
  lib,
  paths,
  ...
}:

{
  imports = [
    ./ssh.nix
  ];

  home.activation.gitConfigFromSecrets = lib.hm.dag.entryAfter [ "sops-nix" "setupLaunchAgents" ] ''
    set -eu
    export PATH=${pkgs.git}/bin:$PATH
    export PROFILE=${config.sops.secrets."profile.edn".path}
    ${pkgs.babashka}/bin/bb ${paths.scripts}/git_config_from_secrets.clj
  '';

}
