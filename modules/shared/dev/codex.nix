{
  config,
  lib,
  paths,
  pkgs,
  ...
}:

let
  codexHome = "${config.xdg.configHome}/codex";
  source = "${paths.dotfiles}/codex";
  agentFiles = lib.filterAttrs (name: type: type == "regular" && lib.hasSuffix ".toml" name) (
    builtins.readDir (source + "/agents")
  );
  skillDirs = lib.filterAttrs (_: type: type == "directory") (builtins.readDir (source + "/skills"));
  skillLinks = lib.mapAttrs' (name: _: {
    name = "codex/skills/${name}";
    value.source = source + "/skills/${name}";
  }) skillDirs;
in
{
  home.sessionVariables.CODEX_HOME = codexHome;

  xdg.configFile = {
    "codex/AGENTS.md".source = source + "/AGENTS.md";
    "codex/prompts".source = source + "/prompts";
    "codex/references/tdd".source = source + "/references/tdd";
  }
  // skillLinks;

  # Codex requires a regular TOML. Home Manager removes old links in linkGeneration.
  home.activation.installCodexAgents = lib.hm.dag.entryAfter [ "linkGeneration" ] (
    lib.concatMapStringsSep "\n" (name: ''
      run ${pkgs.coreutils}/bin/install -D -T -m 0644 \
        ${lib.escapeShellArg "${source}/agents/${name}"} \
        ${lib.escapeShellArg "${codexHome}/agents/${name}"}
    '') (builtins.attrNames agentFiles)
  );
}
