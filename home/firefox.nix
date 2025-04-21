{ config, pkgs, lib, ... }:

let
  scriptPath = "/home/elliot/nixos-config/scripts/apply_firefox.py";
in
{
  home.file.".mozilla/".source = ../dotfiles/firefox/;

  programs.firefox.enable = true;
}
