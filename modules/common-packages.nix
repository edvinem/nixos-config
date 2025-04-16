{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    wget
    vscode
    kitty
    stow
    tree
    hyprpaper
    htop
    waybar
    pavucontrol
    file
    spotify
    nmap
  ];
}
