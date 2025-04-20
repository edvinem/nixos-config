{ pkgs, lib, hostname ? null, ... }:

{
  config = {
    home.username = "elliot";
    home.homeDirectory = "/home/elliot";
    home.stateVersion = "23.11";

    stylix.targets.firefox.profileNames = [ "default" ];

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

    stylix = {
      enable = true;
      image = /home/elliot/nixos-config/wallpapers/red_waves.png;
      polarity = "dark";
    };
  };

  
  imports = [
    ./zsh.nix
    ./kitty.nix
    ./hyprland.nix
  ];
}
