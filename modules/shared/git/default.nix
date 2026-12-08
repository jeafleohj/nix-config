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
    export GIT_PROGRAM=${lib.getExe pkgs.git}
    export GPG_PROGRAM=${lib.getExe pkgs.gnupg}
    export PROFILE=${lib.escapeShellArg "${config.sops.defaultSymlinkPath}/${config.sops.secrets."profile.edn".name}"}
    ${pkgs.babashka}/bin/bb ${paths.scripts}/git_config_from_secrets.clj
  '';

}
