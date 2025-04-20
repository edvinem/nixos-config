{ config, pkgs, ... }:

{
  # Link your p10k config
  home.file.".p10k.zsh".source = ../dotfiles/zsh/.p10k.zsh;

  programs.zsh = {
    enable = true;
    enableCompletion = true;
    enableBashCompletion = true;
    enableLsColors = true;
    enableGlobalCompInit = false;
    vteIntegration = true; # needed for terminal color + tmux compat

    autosuggestions = {
      enable = true;
      async = true;
      highlightStyle = "fg=8";
    };

    syntaxHighlighting = {
      enable = true;
      highlighters = [ "main" "brackets" "pattern" ];
      styles = {
        alias = "fg=magenta";
        builtin = "fg=green";
        function = "fg=blue";
        command = "fg=cyan";
        path = "fg=yellow";
        globs = "fg=red";
      };
    };

    shellAliases = {
      ls = "ls -la --color=auto";
      vim = "nvim";
      c = "clear";
      icat = "kitten icat";
      nano = "nano -c";
      home = "cd ~";
      wifi = "nmtui";
      rm = "rm -rf";
      lsblk = "lsblk -mf";
    };

    initExtra = ''
      # Zinit install
      if [[ ! -f ~/.zinit/bin/zinit.zsh ]]; then
        mkdir -p ~/.zinit
        git clone https://github.com/zdharma-continuum/zinit ~/.zinit/bin
      fi
      source ~/.zinit/bin/zinit.zsh

      # Plugins
      zinit light zsh-users/zsh-autosuggestions
      zinit light zsh-users/zsh-syntax-highlighting
      zinit light jeffreytse/zsh-vi-mode
      zinit light zsh-users/zsh-completions

      # Theme
      zinit light romkatv/powerlevel10k
      [[ -f ~/.p10k.zsh ]] && source ~/.p10k.zsh

      # Shell Tools
      eval "$(zoxide init zsh)"

      # Keybindings (emacs style)
      bindkey -e
      bindkey '^p' history-search-backward
      bindkey '^n' history-search-forward

      # History config
      HISTFILE=~/.zsh_history
      HISTSIZE=5000
      SAVEHIST=5000
      setopt HIST_IGNORE_DUPS
      setopt SHARE_HISTORY
    '';
  };
}
