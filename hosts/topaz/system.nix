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
    device = "/dev/sda"; # Required for "bios" type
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
  networking.deluge.enable = false;

  security.firewall.enable = true;
  security.apparmor.enable = true;

  packages.sec-tools.enable = true;
  packages.hax-tools.enable = true;
  packages.packages.enable = true;

  imports = [
    ../adef/modules.nix
    ../adef/inputs.nix
   ];

}
