{ config, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
  ];
  
  #system.nixos.tags = [ "force-rebuild-003" ];

  system.stateVersion = "24.11";

  # Flake
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # Bootloader
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Hostname
  networking.hostName = "nvidiahost";
  networking.networkmanager.enable = true;

  # Default system
  powerManagement.cpuFreqGovernor = "performance";

  time.timeZone = "Europe/Stockholm";
  
  qt = {
    enable = true;
    platformTheme = "qt5ct";
    style = "kvantum";
  }

  services.mullvad-vpn.enable = true;

  services.getty.autologinUser = "elliot";

  nixpkgs.config.allowUnfree = true;

  #programs = {
  #  zsh.enable = true;
  #  git.enable = true;
  #};


}
