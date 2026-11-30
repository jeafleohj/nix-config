{ paths, pkgs, ... }:

{
  imports = [
    ./zellij.nix
  ];

  programs.wezterm.enable = true;

  programs.ghostty = {
    enable = true;
    package = if pkgs.stdenv.hostPlatform.isDarwin then pkgs.ghostty-bin else pkgs.ghostty;
  };

  xdg.configFile."ghostty".source = paths.dotfiles + "/ghostty";
  xdg.configFile."wezterm".source = paths.dotfiles + "/wezterm";
}
