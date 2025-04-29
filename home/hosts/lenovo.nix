{ config, pkgs, lib, ... }:

{
  config = {
    home.file = lib.mkIf (config.networking.hostName or "" == "lenovo") {
      ".config/hypr/hyprpaper.conf".source = ../../hosts/lenovo/dotfiles/hypr/hyprpaper.conf;
    };
  };
}
2