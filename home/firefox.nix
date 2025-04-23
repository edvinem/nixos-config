{ config, pkgs, lib, ... }:

{
  home.file.".mozilla/firefox/default/chrome/userChrome.css".source = ../dotfiles/firefox/default/chrome/userChrome.css;

  programs.firefox.enable = true;
}
