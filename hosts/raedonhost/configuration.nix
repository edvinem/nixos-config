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

  # Hostname
  networking.hostName = "raedonhost";
 
  programs.zsh.enable = true;

  nixpkgs.config.allowUnfree = true;

  #environment.variables = {
  #  QT_QPA_PLATFORMTHEME = "qt6ct";
  #  QT_STYLE_OVERRIDE = "kvantum";
  #  KVANTUM_THEME = "Fluent-Dark";
  #  QT_PLUGIN_PATH = "${pkgs.qt6Packages.qtstyleplugin-kvantum}/lib/qt-6/plugins";
  #};

}
