{ config, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
  ];
  
  system.nixos.tags = [ "force-new-build-002" ];

  system.stateVersion = "24.11";

  # Bootloader
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Hostname and Networking
  networking.hostName = "raedonhost";
  networking.defaultGateway = { 
    address = "192.168.1.1";
    interface = "enp22s0";
  };


  programs.zsh.enable = true;

  nixpkgs.config.allowUnfree = true;
}
