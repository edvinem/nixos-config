{ pkgs, lib, hostname ? null, ... }:

{
  config = {

    home.username = "elliot";
    home.homeDirectory = "/home/elliot";
    home.stateVersion = "23.11";

    programs.home-manager.enable = true;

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
      kdePackages.dolphin
      qt6ct
      qt6Packages.qtstyleplugin-kvantum
      papirus-icon-theme
    ];
  };

  imports = [
    ./zsh.nix
    ./kitty.nix
    ./stylix.nix
    ./dolphin.nix
    ./hyprland.nix
  ];
}
