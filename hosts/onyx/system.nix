{ config, pkgs, ... }: 

{
  ### SYSTEM ###
  networking.hostName = "onyx";
  system.stateVersion = "25.11";
  system.nixos.tags = [ "onyx-init" ];

  ### USER ###
  users.users.elliot = {
    isNormalUser = true;
    home = "/home/elliot";
    description = "";
    shell = pkgs.zsh;
    group = "elliot";
    extraGroups = [ "wheel" "networkmanager" ];
  };
  users.groups.elliot = {};

  ### Bootloader ###
  boot.loader = {
    systemd-boot.enable = true;
    efi.canTouchEfiVariables = true;
  };

  ### MISC ###
  programs.zsh.enable = true;

  ### MODULES ###
  system.core.enable = true;
  system.core.cpuGovernor = "performance";
  system.kernel.flavor = "latest";

  system.keyboard.enable = true;
  system.sound.enable = true;

  desktop.hyprland.enable = true;
  hardware.nvidia.enable = true;

  networking.mullvad.enable = true;
  networking.ssh.enable = true;

  security.firewall.enable = true;
  security.sec-tools.enable = true;
  security.hax-tools.enable = true;
  selinux.enable = true;

  ### MODULE IMPORTS ###
  imports = [
    ../../modules/core/core.nix
    ../../modules/core/keyboard.nix
    ../../modules/core/sound.nix

    ../../modules/desktop/hyprland.nix
    ../../modules/desktop/nvidia.nix

    ../../modules/networking/mullvad.nix
    ../../modules/networking/ssh.nix

    ../../modules/security/nftables.nix
    ../../modules/packages/sec-tools.nix
    ../../modules/packages/hax-tools.nix
    ../../modules/security/apparmor.nix
  ];
}
