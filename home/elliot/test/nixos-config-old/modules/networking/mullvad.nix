# mullvad.nix
{ lib, config, pkgs, ... }:

with lib;

{
  options.networking.mullvad.enable = mkEnableOption "Enable Mullvad VPN setup.";

  config = mkIf config.networking.mullvad.enable {
    services.mullvad-vpn.enable = true;
  };
}