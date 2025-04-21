{ config, pkgs, lib, ... }:

let
  scriptPath = "/home/elliot/nixos-config/scripts/apply_firefox.py";
in
{
  programs.firefox.enable = true;
}
