{ config, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
  ];
  
  system.nixos.tags = [ "force-new-build-002" ];

  system.stateVersion = "24.11";

  # Bootloader

  boot.loader = {
    grub = {
      enable = true;
      device = "/dev/sda";
    };
  };

  boot.loader.systemd-boot.enable = false;
  boot.loader.efi.canTouchEfiVariables = false;

  # Hostname
  networking.hostName = "lenovo";
  
  # Enable zsh 
  programs.zsh.enable = true;

  # Modules
  security.sec-tools.enable = true;
  security.hax-tools.enable = true;

  nixpkgs.config.allowUnfree = true;

}
