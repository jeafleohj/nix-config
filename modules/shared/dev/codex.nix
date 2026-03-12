{
  config,
  lib,
  paths,
  ...
}:

let
  codexHome = "${config.xdg.configHome}/codex";
  source = "${paths.dotfiles}/codex";
  skillDirs = lib.filterAttrs (_: type: type == "directory") (builtins.readDir (source + "/skills"));
  skillLinks = lib.mapAttrs' (name: _: {
    name = "codex/skills/${name}";
    value.source = source + "/skills/${name}";
  }) skillDirs;
in
{
  home.sessionVariables.CODEX_HOME = codexHome;

  xdg.configFile = {
    "codex/prompts".source = source + "/prompts";
  }
  // skillLinks;
}
