{ paths, pkgs, ... }:

{
  imports = [
    ./zellij.nix
  ];

  programs.wezterm.enable = true;

  programs.ghostty = {
    enable = true;
    package = pkgs.ghostty-bin;
  };

  xdg.configFile."ghostty".source = paths.dotfiles + "/ghostty";
  xdg.configFile."wezterm".source = paths.dotfiles + "/wezterm";
}
