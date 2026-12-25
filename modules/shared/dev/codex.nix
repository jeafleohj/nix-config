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
  settings = import ./codex-settings.nix;
  tomlFormat = pkgs.formats.toml { };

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

  # Keep project trust, plugins and other app-managed state writable.
  home.activation.mergeCodexSettings = lib.hm.dag.entryAfter [ "linkGeneration" ] (
    lib.hm.generators.mkImpureConfigMerger {
      inherit pkgs;
      format = "toml";
      empty = "{}";
      jqOperation = "$dynamic * $static";
      path = "${codexHome}/config.toml";
      staticSettings = tomlFormat.generate "codex-settings.toml" settings;
      mode = "600";
    }
  );

  # Codex requires a regular TOML. Home Manager removes old links in linkGeneration.
  home.activation.installCodexAgents = lib.hm.dag.entryAfter [ "linkGeneration" ] (
    lib.concatMapStringsSep "\n" (name: ''
      run ${pkgs.coreutils}/bin/install -D -T -m 0644 \
        ${lib.escapeShellArg "${source}/agents/${name}"} \
        ${lib.escapeShellArg "${codexHome}/agents/${name}"}
    '') (builtins.attrNames agentFiles)
  );
}
