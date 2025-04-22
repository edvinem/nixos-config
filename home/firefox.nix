{ config, pkgs, lib, ... }:

let
  scriptPath = "/home/elliot/nixos-config/scripts/apply_firefox.py";
in
{
  home.file.".mozilla/firefox/default/chrome/userChrome.css".source = ../dotfiles/firefox/default/chrome/userChrome.css;

  programs.firefox.enable = true;
}
