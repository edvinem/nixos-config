{ config, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ./lenovo.nix
  ];
  
  system.nixos.tags = [ "force-new-build-002" ];

  system.stateVersion = "24.11";

  # Bootloader
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Hostname
  networking.hostName = "lenovo";
  
  # Enable zsh 
  programs.zsh.enable = true;

  nixpkgs.config.allowUnfree = true;

}
