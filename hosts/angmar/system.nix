{ config, pkgs, ... }: 

{
  ### SYSTEM ###
  networking.hostName = "angmar";
  system.stateVersion = "25.11";
  system.nixos.tags = [ "angmar-init" ];

  ### Bootloader ###
  boot.loader = {
    grub.enable = true;
    grub.device = "/dev/sda";
    systemd-boot.enable = false;
    efi.canTouchEfiVariables = false;
  };

  ### MISC ###
  programs.zsh.enable = true;

  ### MODULES ###
  system.core.enable = true;
  system.core.cpuGovernor = "schedutil";
  system.kernel.flavor = "zen";

  system.keyboard.enable = true;
  system.sound.enable = true;

  desktop.hyprland.enable = true;
  hardware.nvidia.enable = true;

  networking.mullvad.enable = true;
  networking.ssh.enable = true;

  security.firewall.enable = true;
  security.sec-tools.enable = true;
  security.hax-tools.enable = true;
  selinux.enable = false; # ändra till true om du vill aktivera

  ### MODULE IMPORTS ###
  imports = [
    ../../modules/core/default-system.nix
    ../../modules/core/keyboard.nix
    ../../modules/core/sound.nix

    ../../modules/desktop/hyprland.nix
    ../../modules/desktop/nvidia.nix

    ../../modules/networking/mullvad.nix
    ../../modules/networking/ssh.nix

    ../../modules/security/firewall.nix
    ../../modules/packages/sec-tools.nix
    ../../modules/packages/hax-tools.nix
    ../../modules/security/selinux.nix
  ];
}
