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
  #nixpkgs.config.allowUnfree = true;

  ### MODULES ###
  security.sec-tools.enable = true;
  security.hax-tools.enable = true;

  imports = [
    (import ../../modules/system)
  ];
}
