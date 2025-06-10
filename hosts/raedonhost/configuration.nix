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
  networking.defaultGateway = "192.168.1.1";



  # Interfaces
  # networking.interfaces = {
  #   enp22s0 = {
  #     ipv4 = {
  #       addresses = [
  #         {
  #           address = "192.168.1.125";
  #           prefixLength = 25;
  #           metric = 100;
  #         }
  #       ];
  #     };
  #   };

  #   enp23s0 = {
  #     ipv4 = {
  #       addresses = [
  #         {
  #           address = "10.10.10.125";
  #           prefixLength = 25;
  #           metric = 101;
  #         }
  #       ];
  #     };
  #   };
  # };

  programs.zsh.enable = true;

  nixpkgs.config.allowUnfree = true;
  
}
