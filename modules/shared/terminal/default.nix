{ paths, pkgs, ... }:

{
  imports = [
    ./zellij.nix
  ];

  programs.alacritty.enable = true;

  programs.wezterm.enable = true;

  programs.ghostty = {
    enable = true;
    package = pkgs.ghostty-bin;
  };

  xdg.configFile."alacritty".source = paths.dotfiles + "/alacritty";

  xdg.configFile."wezterm".source = paths.dotfiles + "/wezterm";
}
