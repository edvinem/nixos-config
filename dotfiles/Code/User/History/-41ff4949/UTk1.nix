{ config, pkgs, lib, hostname ? null, ... }:

{
  home.username = "elliot";
  home.homeDirectory = "/home/elliot";
  home.stateVersion = "23.11";

  programs.home-manager.enable = true;

  stylix.targets.firefox.profileNames = [ "default" ];

  home.sessionVariables = {
    XDG_SESSION_TYPE = "wayland";
    XDG_CURRENT_DESKTOP = "Hyprland";
    NIXOS_OZONE_WL = "1";
  };

  imports = [
    ./kitty.nix
    ./hyprland.nix
    ./zsh.nix
  ];

  # Git config
  programs.git = {
    enable = true;
    userName = "Elliot Marcusson";
    userEmail = "git@emarcusson.se";
  };

  # Firefox
  programs.firefox.enable = true;

  # Shared + host-specific packages
  home.packages = with pkgs; [
    zoxide
    fzf
    zsh-powerlevel10k
  ] ++ lib.optionals (hostname == "nvidiahost") [
    nvidia-settings
  ];
}
