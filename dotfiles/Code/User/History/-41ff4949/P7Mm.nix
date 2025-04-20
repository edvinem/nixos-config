{ pkgs, lib, hostname ? null, ... }:

{
  config = {
    home.username = "elliot";
    home.homeDirectory = "/home/elliot";
    home.stateVersion = "23.11";

    stylix = {
      enable = true;
      autoEnable = true;
      image = ../wallpapers/red_waves.png;
      polarity = "dark";

      targets = {
        firefox.profileNames = [ "default" ];
        kitty.enable = true;
        gtk.enable = true;
        kde.enable = true;
      };
    };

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
    ];
  };

  imports = [
    ./zsh.nix
    ./kitty.nix
    ./stylix.nix
    ./hyprland.nix
  ];
}
