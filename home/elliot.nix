{ pkgs, lib, hostname ? null, ... }:

{
  config = {
    home.username = "elliot";
    home.homeDirectory = lib.mkForce "/home/elliot";
    home.stateVersion = "23.11";

    programs.home-manager.enable = true;

    home.file.".config/Code/User/settings.json".source = ../dotfiles/Code/User/settings.json;
    programs.git = {
      enable = true;
      userName = "Elliot Marcusson";
      userEmail = "git@emarcusson.se";
    };

    home.packages = with pkgs; [
      zoxide
      fzf
      zsh-powerlevel10k
      wofi
    ];
  };

  imports = [
    ./zsh.nix
    ./kitty.nix
    ./stylix.nix
    ./firefox.nix
    ./dolphin.nix
    ./hyprland.nix

    # hosts
    ./hosts/lenovo.nix
  ];
}
