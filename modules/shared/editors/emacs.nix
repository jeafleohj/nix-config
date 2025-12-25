{ paths, pkgs, ... }:

{
  programs.emacs = {
    enable = true;
    package = pkgs.emacs;
  };

  xdg.configFile."emacs".source = paths.dotfiles + "/emacs";
}
