{ config, lib, pkgs, modulesPath, ... }:

{
  imports = [ ];

  boot.isContainer = true;
  
  # Proxmox handles fs
  fileSystems."/" = {
    device = "none";
    fsType = "tmpfs";
  };

  swapDevices = [ ];

  networking.useDHCP = lib.mkDefault true;
}