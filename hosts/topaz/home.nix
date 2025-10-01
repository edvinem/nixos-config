{ inputs, pkgs, config, lib, ... }:
{
  home.username = "elliot";
  home.homeDirectory = "/home/elliot";
  home.stateVersion = "25.11";

  home.file = {
    ".config/hypr/hyprcolors.conf".source = lib.mkForce ./dotfiles/hypr/hyprcolors.conf;
    ".config/hypr/hyprstart.conf".source = lib.mkForce ./dotfiles/hypr/hyprstart.conf;
  };
  
  services.getty.autologinUser = "elliot";

  imports = [
    # Core
    ../../home/cli/core.nix
    ../../home/cli/zsh.nix
    ../../home/cli/git.nix

    # Desktop 
    ../../home/desktop/vscode.nix
    ../../home/desktop/dotfiles.nix
    ../../home/desktop/packages.nix
    ../../home/desktop/hyprland.nix

    # Options 
    ../../home/options/stylix.nix
    ../../home/options/gaming.nix
    #../../home/options/auto-login.nix
  ];
}