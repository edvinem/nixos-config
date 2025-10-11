{ config, pkgs, inputs, ... }: 

{
  ### TOPAZ ###
  # Server host. with EFI.
  # No Desktop.

  ### SYSTEM ###
  networking.hostName = "topaz";
  system.stateVersion = "25.11";
  system.nixos.tags = [ "topaz-init" ];

  ### USER ###
  users.users.nixuser = {
    isNormalUser = true;
    home = "/home/nixuser";
    description = "";
    shell = pkgs.zsh;
    group = "nixuser";
    extraGroups = [ "wheel" "networkmanager" ];
  };
  users.groups.nixuser = {};

  ### MISC ###
  programs.zsh.enable = true;

  ### MODULES ###
  system.core.enable = true;
  system.core.cpuGovernor = "performance";
  system.kernel.flavor = "latest";
  system.bootloader = {
    enable = true;
    type = "bios"; # "efi" or "bios" or "none"
    loader = "grub"; # "systemd-boot" or "grub" (bios only)
    secureBoot = true;
    timeout = 0;  # Autoboot when secure
    enableEditor = false;
  };
  
  system.proxmox.enable = true;
  system.keyboard.enable = true;
  system.sound.enable = false;
  system.autoLogin.enable = false;
  
  networking.mullvad.enable = true;
  networking.ssh.enable = true;

  security.firewall.enable = true;
  security.sec-tools.enable = true;
  security.hax-tools.enable = true;
  security.apparmor.enable = true;

  ### MODULE IMPORTS ###
  imports = [
    inputs.lanzaboote.nixosModules.lanzaboote
    ../../modules/core/core.nix
    ../../modules/core/bootloader.nix
    ../../modules/core/proxmox.nix
    ../../modules/core/auto-login.nix
    ../../modules/core/keyboard.nix
    ../../modules/core/sound.nix
    
    ../../modules/networking/mullvad.nix
    ../../modules/networking/ssh.nix

    ../../modules/security/nftables.nix
    ../../modules/packages/sec-tools.nix
    ../../modules/packages/hax-tools.nix
    ../../modules/security/apparmor.nix
  ];
}
