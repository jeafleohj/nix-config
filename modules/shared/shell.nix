{ pkgs, ... }:

{
  programs.zsh = {
    enable = true;
    enableCompletion = true;

    oh-my-zsh = {
      enable = true;
      theme = "ys";
      plugins = [
        "git"
        "docker"
        "fnm"
        "vi-mode"
      ];
    };

    # Load community plugins via pkgs
    plugins = [
      {
        name = "zsh-syntax-highlighting";
        src = pkgs.zsh-syntax-highlighting;
        file = "share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh";
      }
    ];

    initContent = ''
      # Atuin shell integration (sets ATUIN_SESSION)
      if command -v atuin >/dev/null 2>&1; then
        eval "$(atuin init zsh --disable-up-arrow)"
      fi

      if [[ -n "$IN_NIX_SHELL" ]]; then
        PROMPT="%F{green}[nix-shell]%f $PROMPT"
      fi

      # Fast Node Manager: set env and auto-switch on cd
      if command -v fnm >/dev/null 2>&1; then
        eval "$(fnm env --use-on-cd)"
      fi
    '';

    shellAliases = {
      # Prefer GNU ls with color support over macOS BSD ls defaults
      ls = "${pkgs.coreutils}/bin/ls --color=auto";
      ll = "ls -lah";
      gs = "git status";
    };
  };

}
