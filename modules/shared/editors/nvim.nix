{ pkgs, paths, ... }:

{
  programs.neovim = {
    enable = true;
    defaultEditor = true;
    package = pkgs.neovim-unwrapped;
    viAlias = true;
    vimAlias = true;
  };
  xdg.configFile."nvim".source = paths.dotfiles + "/nvim";
}
