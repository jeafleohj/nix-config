{ pkgs, ... }:

{
  home.packages =
    with pkgs;
    [
      clojure-lsp
      docker-language-server
      gopls
      haskell-language-server
      just-lsp
      lua-language-server
      nil
      pyright
      tombi
      vtsls
      vue-language-server
      yaml-language-server
    ]
    ++ (with nodePackages; [
      bash-language-server
      typescript-language-server
      vscode-json-languageserver
    ]);

  home.sessionVariables = {
    VUE_LANGUAGE_SERVER_PATH = "${pkgs.vue-language-server}/lib/language-tools/packages/language-server";
    VUE_TYPESCRIPT_PLUGIN_PATH = "${pkgs.vue-language-server}/lib/language-tools/packages/typescript-plugin";
  };
}
