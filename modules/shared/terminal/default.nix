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

  xdg.configFile."ghostty/config".source = paths.dotfiles + "/ghostty/config";
  xdg.configFile."wezterm".source = paths.dotfiles + "/wezterm";
}
