{ config, pkgs, lib, hostname, ... }:

{
  home.file = {
    ".config/hypr/hyprpaper.conf".source = lib.mkForce ../../hosts/lenovo/dotfiles/hypr/hyprpaper.conf;
    ".config/hypr/hyprcolors.conf".source = lib.mkForce ../../hosts/lenovo/dotfiles/hypr/hyprcolors.conf;
    #".config/hypr/hyprstart.conf".source = lib.mkForce ../../hosts/lenovo/dotfiles/hypr/hyprpaper.conf;

  };


}
