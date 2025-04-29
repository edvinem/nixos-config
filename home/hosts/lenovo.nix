{ config, pkgs, lib, ... }:

{
  home.file = lib.mkIf (config.networking.hostName == "lenovo") {
    ".config/hypr/hyprpaper.conf".source = ../../hosts/lenovo/dotfiles/hypr/hyprpaper.conf;
  };
}
