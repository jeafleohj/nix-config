{ pkgs, ... }:

{
  home.packages = with pkgs; [
    bash-language-server
    clojure-lsp
    docker-language-server
    gopls
    haskell-language-server
    just-lsp
    lua-language-server
    nil
    pyright
    rust-analyzer
    tinymist
    typescript-language-server
    tombi
    vtsls
    vscode-json-languageserver
    vue-language-server
    yaml-language-server
  ];

  home.sessionVariables = {
    VUE_LANGUAGE_SERVER_PATH = "${pkgs.vue-language-server}/lib/language-tools/packages/language-server";
    VUE_TYPESCRIPT_PLUGIN_PATH = "${pkgs.vue-language-server}/lib/language-tools/packages/typescript-plugin";
  };
}
