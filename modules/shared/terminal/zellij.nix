{ paths, ... }:

{
  programs.zellij.enable = true;
  xdg.configFile."zellij".source = paths.dotfiles + "/zellij";
}
