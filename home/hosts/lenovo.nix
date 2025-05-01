{ config, pkgs, lib, hostname, ... }:

{
  #stylix = {
  #  image = lib.mkForce ../../wallpapers/fire-skull.jpg;
  #  base16Scheme = lib.mkForce ../../colors/my16fire-skull.yaml;
  #};

  home.file = {
    ".config/hypr/hyprpaper.conf".source = lib.mkForce ../../hosts/lenovo/dotfiles/hypr/hyprpaper.conf;
    ".config/hypr/hyprcolors.conf".source = lib.mkForce ../../hosts/lenovo/dotfiles/hypr/hyprcolors.conf;
    ".mozilla/firefox/default/chrome/userChrome.css".source = lib.mkForce ../../hosts/lenovo/dotfiles/firefox/default/chrome/userChrome.css;
  };
}
