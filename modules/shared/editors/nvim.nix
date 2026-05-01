{ pkgs, paths, ... }:

{
  programs.neovim = {
    enable = true;
    defaultEditor = true;
    package = pkgs.neovim-unwrapped;
    viAlias = true;
    vimAlias = true;
    withRuby = false;
    withPython3 = false;
  };
  xdg.configFile."nvim".source = paths.dotfiles + "/nvim";
}
