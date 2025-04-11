{ config, pkgs, ... }:
{
  home.username = "elliot";
  home.homeDirectory = "/home/elliot";
  home.stateVersion = "23.11";

  programs.home-manager.enable = true;

  home.packages = with pkgs; [
    kitty
    zoxide
    fzf
    powerlevel10k
  ];

  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    initExtraBeforeCompInit = "export ZSH_COMPDUMP=$XDG_CACHE_HOME/zsh/zcompdump-$HOST";
    initExtra = ''
      bindkey -e
      bindkey '^p' history-search-backward
      bindkey '^n' history-search-forward
      eval "$(zoxide init zsh)"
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
    oh-my-zsh = {
      enable = true;
      theme = "powerlevel10k/powerlevel10k";
      plugins = [ "git" "sudo" "aws" "kubectl" "kubectx" "command-not-found" ];
    };
  };
}
