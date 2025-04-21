{ config, pkgs, lib, ... }:

let
  scriptPath = "/home/elliot/nixos-config/scripts/apply_firefox.py";
in
{
  programs.firefox.enable = true;

  home.activation.applyFirefoxConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    echo "▶ Running apply_firefox.py..."
    ${pkgs.python3}/bin/python3 ${scriptPath}
  '';
}
