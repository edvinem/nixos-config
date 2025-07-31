{ pkgs, ... }:

{
  home.packages = with pkgs; [
    kitty
    zsh
    git
    curl
    btop
    htop
    firefox
    # whatever else you want installed
  ];
}