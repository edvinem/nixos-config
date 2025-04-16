{ pkgs, ... }: {
  programs.zsh = {
    enable = true;
    enableCompletion = true;

    initExtra = ''
      # Start zinit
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

      # Init
      [[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh
      eval "$(zoxide init zsh)"
      bindkey -e
      bindkey '^p' history-search-backward
      bindkey '^n' history-search-forward

      # Aliases
      alias ls='ls -la --color'
      alias vim='nvim'
      alias c='clear'
      alias icat='kitten icat'
      alias nano='nano -c'
      alias home='cd ~'
      alias wifi='nmtui'
      alias rm='rm -rf'
      alias lsblk='lsblk -mf'
    '';
  };
}
