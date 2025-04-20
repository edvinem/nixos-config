{ config, pkgs, ... }:

{
  home.username = "elliot";
  home.homeDirectory = "/home/elliot";
  home.stateVersion = "23.11";

  # Hyprland dotfiles
  # home.file.".config/hypr".source = hyprDotfiles;
  home.file.".config/hypr/hyprland.conf".source = ./dotfiles/hypr/hyprland.conf;
  home.file.".config/hypr/hyprpaper.conf".source = ./dotfiles/hypr/hyprpaper.conf;
  home.file.".config/hypr/keybinds.conf".source = ./dotfiles/hypr/keybinds.conf;
  home.file.".p10k.zsh".source = ./dotfiles/zsh/.p10k.zsh;

  programs.home-manager.enable = true;
  
  # kitty:
  programs.kitty = {
    enable = true;
    font.name = "FiraCode Nerd Font";
    shellIntegration.enableZshIntegration = true;
  };


  programs.firefox.enable = true;
  stylix.targets.firefox.profileNames = [ "default" ];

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
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    oh-my-zsh = {
      enable = true;
      plugins = [ "git" "sudo" "aws" "kubectl" "kubectx" "command-not-found" ];
    };
    initExtra = ''
      source ${pkgs.zsh-powerlevel10k}/share/zsh-powerlevel10k/powerlevel10k.zsh-theme
      [[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh
      eval "$(zoxide init zsh)"
      bindkey -e
      bindkey '^p' history-search-backward
      bindkey '^n' history-search-forward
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
