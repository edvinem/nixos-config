{ config, pkgs, ... }:

{
  home.username = "elliot";
  home.homeDirectory = "/home/elliot";
  home.stateVersion = "23.11";

  # Hyprland dotfiles
  home.file.".config/hypr".source = /home/elliot/nixos-config/dotfiles/hypr;

  programs.home-manager.enable = true;
  programs.firefox.enable = true;

  programs.git = {
    enable = true;
    userName = "Elliot Marcusson";
    userEmail = "git@emarcusson.se";
  };

  home.packages = with pkgs; [
    kitty
    zoxide
    fzf
    zsh-powerlevel10k
  ];

  programs.zsh = {
    enable = true;
    # promptInit = "source ${pkgs.zsh-powerlevel10k}/share/zsh-powerlevel10k/powerlevel10k.zsh-theme";
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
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
      plugins = [ "git" "sudo" "aws" "kubectl" "kubectx" "command-not-found" ];
    };
  };
}
