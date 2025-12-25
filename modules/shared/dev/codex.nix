{
  config,
  paths,
  ...
}:

let
  codexHome = "${config.xdg.configHome}/codex";
in
{
  home.sessionVariables.CODEX_HOME = codexHome;

  xdg.configFile."codex/prompts".source = paths.dotfiles + "/codex-prompts";
}
