{ pkgs, ... }:

{
  home.packages = with pkgs; [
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