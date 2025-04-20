{ config, pkgs, ... }:

{
  home.username = "elliot";
  home.homeDirectory = "/home/elliot";

  programs.zsh.enable = true;
  programs.kitty.enable = true;
  programs.firefox.enable = true;

  home.packages = with pkgs; [
    git
    neovim
    stow
    tree
    wget
    curl
    spotify
  ];

  fonts.fontconfig.enable = true;

  home.stateVersion = "24.11";
}
