{ config, pkgs, ... }: 

{
  ### SYSTEM ###
  networking.hostName = "topaz";
  system.stateVersion = "25.11";
  system.nixos.tags = [ "topaz-init" ];

  ### Bootloader ###
  boot.loader = {
    systemd-boot.enable = true;
    efi.canTouchEfiVariables = true;
  };

  ### MISC ###
  programs.zsh.enable = true;

  ### MODULES ###
  system.core.enable = true;
  system.core.cpuGovernor = "ondemand";
  system.kernel.flavor = "zen";

  system.keyboard.enable = true;
  system.sound.enable = true;
  system.autoLogin.enable = true;
  
  desktop.hyprland.enable = true;
  hardware.nvidia.enable = false;

  networking.mullvad.enable = true;
  networking.ssh.enable = true;

  security.firewall.enable = true;
  security.sec-tools.enable = true;
  security.hax-tools.enable = true;
  apparmor.enable = true;

  ### MODULE IMPORTS ###
  imports = [
    ../../modules/core/core.nix
    ../../modules/core/auto-login.nix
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
