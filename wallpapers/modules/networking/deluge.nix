# deluge.nix
{ lib, config, pkgs, ... }:

with lib;

{
  options.networking.deluge.enable = mkEnableOption "Enable Deluge.";

  config = mkIf config.networking.deluge.enable {
    services.deluge = {
      enable = true;
      web.enable = true;
    };
  };
}