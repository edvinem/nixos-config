{ lib, config, ... }:

with lib;

{
  options.system.proxmox.enable = mkEnableOption "Enable Proxmox Options";

  config = mkIf config.system.proxmox.enable {
    services.qemuGuest.enable = true;
    services.spice-vdagentd.enable = true;
  };
}