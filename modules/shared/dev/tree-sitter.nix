{
  pkgs,
  lib,
  config,
  ...
}:

let
  tsGrammars = with pkgs.tree-sitter-grammars; [
    {
      name = "bash";
      pkg = tree-sitter-bash;
    }
    {
      name = "clojure";
      pkg = tree-sitter-clojure;
    }
    {
      name = "css";
      pkg = tree-sitter-css;
    }
    {
      name = "dockerfile";
      pkg = tree-sitter-dockerfile;
    }
    {
      name = "go";
      pkg = tree-sitter-go;
    }
    {
      name = "gomod";
      pkg = tree-sitter-gomod;
    }
    {
      name = "haskell";
      pkg = tree-sitter-haskell;
    }
    {
      name = "html";
      pkg = tree-sitter-html;
    }
    {
      name = "javascript";
      pkg = tree-sitter-javascript;
    }
    {
      name = "just";
      pkg = tree-sitter-just;
    }
    {
      name = "lua";
      pkg = tree-sitter-lua;
    }
    {
      name = "make";
      pkg = tree-sitter-make;
    }
    {
      name = "markdown";
      pkg = tree-sitter-markdown;
    }
    {
      name = "nix";
      pkg = tree-sitter-nix;
    }
    {
      name = "python";
      pkg = tree-sitter-python;
    }
    {
      name = "regex";
      pkg = tree-sitter-regex;
    }
    {
      name = "rust";
      pkg = tree-sitter-rust;
    }
    {
      name = "sql";
      pkg = tree-sitter-sql;
    }
    {
      name = "toml";
      pkg = tree-sitter-toml;
    }
    {
      name = "tsx";
      pkg = tree-sitter-tsx;
    }
    {
      name = "typescript";
      pkg = tree-sitter-typescript;
    }
    {
      name = "yaml";
      pkg = tree-sitter-yaml;
    }
  ];

  tsBundle = pkgs.runCommandLocal "tree-sitter-grammars-bundle" { } (
    let
      libExt = pkgs.stdenv.hostPlatform.extensions.sharedLibrary;
    in
    ''
      set -euo pipefail
      export PATH=${lib.makeBinPath [ pkgs.coreutils ]}
      mkdir -p "$out/lib" "$out/share/tree-sitter"
    ''
    + lib.concatStringsSep "\n" (
      map (g: ''
        src=${g.pkg}
        grammarDir="$out/share/tree-sitter/${g.name}"
        mkdir -p "$grammarDir/"
        cp -R ${g.pkg}/. "$grammarDir/"
        ln -s $grammarDir/parser "$out/share/tree-sitter/libtree-sitter-${g.name}${libExt}"
      '') tsGrammars
    )
  );

in
{
  # xdg.enable = true;
  xdg.dataFile."tree-sitter/grammars".source = "${tsBundle}/share/tree-sitter";

  # Export absolute path so it works even if $XDG_DATA_HOME isn't inherited
  home.sessionVariables.TREE_SITTER_GRAMMARS_DIR = "${config.xdg.dataHome}/tree-sitter/grammars";

  home.packages = with pkgs; [
    tree-sitter
  ];
}
