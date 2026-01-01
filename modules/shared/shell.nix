{ paths, pkgs, ... }:

{
  programs.zsh = {
    enable = true;
    enableCompletion = true;

    # Ensure Nix is on PATH for login shells (macOS)
    profileExtra = ''
      if [ -r /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh ]; then
        . /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
      elif [ -r /nix/var/nix/profiles/default/etc/profile.d/nix.sh ]; then
        . /nix/var/nix/profiles/default/etc/profile.d/nix.sh
      elif [ -r "$HOME/.nix-profile/etc/profile.d/nix.sh" ]; then
        . "$HOME/.nix-profile/etc/profile.d/nix.sh"
      fi
      # Source Home Manager session vars (adds HM profile bin to PATH)
      if [ -r "$HOME/.nix-profile/etc/profile.d/hm-session-vars.sh" ]; then
        . "$HOME/.nix-profile/etc/profile.d/hm-session-vars.sh"
      fi
    '';

    oh-my-zsh = {
      enable = true;
      theme = "ys";
      plugins = [ "git" "z" "docker" "fnm" ];
    };

    # Load community plugins via pkgs
    plugins = [
      {
        name = "zsh-autosuggestions";
        src = pkgs.zsh-autosuggestions;
        file = "share/zsh-autosuggestions/zsh-autosuggestions.zsh";
      }
      {
        name = "zsh-syntax-highlighting";
        src = pkgs.zsh-syntax-highlighting;
        file = "share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh";
      }
    ];

    initContent = ''
      # Make sure Nix is available for non-login shells too
      if [ -z "''${NIX_PROFILES-}" ]; then
        if [ -r /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh ]; then
          . /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
        elif [ -r /nix/var/nix/profiles/default/etc/profile.d/nix.sh ]; then
          . /nix/var/nix/profiles/default/etc/profile.d/nix.sh
        elif [ -r "$HOME/.nix-profile/etc/profile.d/nix.sh" ]; then
          . "$HOME/.nix-profile/etc/profile.d/nix.sh"
        fi
      fi

      # Ensure HM session vars for non-login shells
      if [ -r "$HOME/.nix-profile/etc/profile.d/hm-session-vars.sh" ]; then
        . "$HOME/.nix-profile/etc/profile.d/hm-session-vars.sh"
      fi

      # Fast Node Manager: set env and auto-switch on cd
      if command -v fnm >/dev/null 2>&1; then
        eval "$(fnm env --use-on-cd)"
      fi

      # Atuin shell integration (sets ATUIN_SESSION)
      if command -v atuin >/dev/null 2>&1; then
        eval "$(atuin init zsh)"
      fi

      # Load secrets exported as KEY=VALUE (if present), filtering invalid lines
      if [ -f "$HOME/.config/secrets/myapp.env" ]; then
        tmp_env="$(mktemp)"
        while IFS= read -r line; do
          # skip empty lines
          [ -z "$line" ] && continue
          # skip comments
          case "$line" in \#*) continue ;; esac
          # accept only KEY=VALUE where KEY starts with letter or underscore
          case "$line" in [A-Za-z_]*=*) printf '%s\n' "$line" >> "$tmp_env" ;; esac
        done < "$HOME/.config/secrets/myapp.env"
        set -a; . "$tmp_env"; set +a
        rm -f "$tmp_env"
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
