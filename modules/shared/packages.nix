{ pkgs, ... }:
{
  fonts.fontconfig.enable = true;

  home.packages = with pkgs; [
    bash
    ripgrep
    atuin
    fd
    tree
    git
    coreutils
    fnm
    bottom
    babashka
    cljfmt
    leetcode-cli
    nixpkgs-review
    osv-scanner
    go
    gh
    black
    ruff # format python
    # Secrets tooling (use age keyfile; no SSH plugin required)
    sops
    age
    awscli2
    aws-cdk-cli
    ssm-session-manager-plugin
    just
    pnpm
    nerd-fonts.jetbrains-mono
    ghc
    cabal-install
    stack
    postgresql
    python315
    typst
    rust-bin.stable.latest.default
  ];
}
