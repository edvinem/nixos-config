{ pkgs, lib, ... }:

{
  home.packages = with pkgs; [
    home-manager
    zoxide
    fzf
    qt6Packages.qt6ct
    zsh-powerlevel10k
    wofi
    home-manager
    vlc
    waybar
    helix
    vesktop
    yazi
    doublecmd
    tor-browser
    kdePackages.dolphin
    spotify
  ];
}
