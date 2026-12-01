{
  lib,
  usePersonalSecrets,
  ...
}:
{
  imports = [
    ./packages.nix
    ./xdg.nix
    ./terminal
    ./editors
    ./shell.nix
    ./dev
    ./security
  ]
  ++ lib.optionals usePersonalSecrets [
    ./sops.nix
    ./git
  ];

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
    # enableBashIntegration = true;
    enableZshIntegration = true;
  };

  programs.nh.enable = true;

  programs.git = lib.mkIf (!usePersonalSecrets) {
    enable = true;
    signing.format = "openpgp";
    settings.commit.gpgSign = true;
  };
}
