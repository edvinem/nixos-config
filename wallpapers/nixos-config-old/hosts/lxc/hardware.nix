{ config, lib, pkgs, modulesPath, ... }:

{
  imports = [ ];

  boot.isContainer = true;
  
  swapDevices = [ ];

  networking.useDHCP = lib.mkDefault true;
}