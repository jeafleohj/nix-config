{ paths, ... }:

{
  xdg.configFile."just".source = paths.dotfiles + "/just";
  xdg.configFile."tombi/config.toml".source = paths.dotfiles + "/tombi/config.toml";
  xdg.configFile."atuin/config.toml".source = paths.dotfiles + "/atuin/config.toml";
  xdg.configFile."git/ignore".source = paths.dotfiles + "/git/ignore";
}
