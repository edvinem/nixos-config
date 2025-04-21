{ pkgs, ... }:

let
  scriptPath = "/home/elliot/nixos-config/scripts/apply_firefox.py";
in
{
  system.activationScripts.applyFirefox = {
    text = ''
      echo "Running apply_firefox.py..."
      ${pkgs.python3}/bin/python3 ${scriptPath}
    '';
  };
}
