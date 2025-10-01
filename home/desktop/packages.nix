{ pkgs, lib, ... }:

{
  home.packages = with pkgs; [
    home-manager
    zoxide
    fzf
    qt6ct
    zsh-powerlevel10k
    wofi
    home-manager
    vlc
    spotify
    discord
    waybar
    helix
    vesktop
    yazi
    tor-browser-bundle-bin
  ];
}