{ config, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
  ];
  
  #system.nixos.tags = [ "force-rebuild-003" ];

  system.stateVersion = "24.11";


  # Bootloader
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Hostname
  networking.hostName = "nvidiahost";

  nixpkgs.config.allowUnfree = true;

}
