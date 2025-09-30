{ inputs, pkgs, config, ... }:
{
  home.username = "elliot";
  home.homeDirectory = "/home/elliot";
  home.stateVersion = "25.11";

  home.file = {
    ".config/hypr/hyprcolors.conf".source = lib.mkForce ../../dotfiles/hypr/hyprcolors.conf;
    ".config/hypr/hyprstart.conf".source = lib.mkForce ../../dotfiles/hypr/hyprstart.conf;
  };
  
  imports = [
    ../../home/modules/profiles/gaming.nix  # Gaming setup
  ];
}