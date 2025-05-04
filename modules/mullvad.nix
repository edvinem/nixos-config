{ config, pkgs, lib, ... }:

{
  services.mullvad-vpn.enable = true;
  #services.mullvad-vpn.package = pkgs.mullvad-vpn;
  #systemd.services.mullvad-daemon.wantedBy = lib.mkForce [];
  #systemd.services.mullvad-daemon.after = [ "network-online.target" ];

  services.deluge = {
    enable = true;
    web.enable = true;
  };
}
