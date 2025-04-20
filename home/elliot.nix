{ pkgs, lib, hostname ? null, ... }:

{
  config = {

    home.username = "elliot";
    home.homeDirectory = "/home/elliot";
    home.stateVersion = "23.11";

    programs.home-manager.enable = true;

    # Dolphin dots
    home.file.".config/kdeglobals".source = ../dotfiles/dolphin/kdeglobals;
    home.file.".config/Kvantum/KvRedBlur/Kvantum.kvconfig".source = ../dotfiles/dolphin/kvantum/KvRedBlur/Kvantum.kvconfig;

    programs.git = {
      enable = true;
      userName = "Elliot Marcusson";
      userEmail = "git@emarcusson.se";
    };

    programs.firefox.enable = true;

    home.packages = with pkgs; [
      zoxide
      fzf
      zsh-powerlevel10k
      dolphin
      qt6ct
      kvantum
      papirus-icon-theme
    ];
  };

  imports = [
    ./zsh.nix
    ./kitty.nix
    ./stylix.nix
    ./hyprland.nix
  ];
}
