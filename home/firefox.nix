{ config, pkgs, lib, ... }:

{
  home.file.".mozilla/firefox/default/chrome/userChrome.css".source = ../dotfiles/firefox/default/chrome/userChrome.css;
  home.file.".mozilla/firefox/profiles.ini" = {
    source = ../dotfiles/firefox/profiles.ini;
    force = true;
  };
  programs.firefox.enable = true;
}
