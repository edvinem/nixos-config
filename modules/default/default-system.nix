{ config, pkgs, ...}:

{
  # NMTUI
  networking.networkmanager.enable = true;

  # Time Zone
  time.timeZone = "Europe/Stockholm";

  # CPU Governer
  powerManagement.cpuFreqGovernor = "performance";

  # NixOS
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  nixpkgs.config.allowUnfree = true;

  # QT
  qt = {
    enable = true;
    platformTheme = "qt5ct";
    style = "kvantum";
  };
  
  boot.loader.timeout = 1;
  boot.loader.systemd-boot.editor = false;

  security.sudo.enable = true;
  services.dbus.enable = true;
  security.polkit.enable = true;

  users.users.elliot = {
    isNormalUser = true;
    home = "/home/elliot";
    description = "Elliot Marcusson";
    shell = pkgs.zsh;
    group = "elliot";
    extraGroups = [ "wheel" "networkmanager" ]; # optional but useful
  };

  users.groups.elliot = {};

  #security.wrapperDir = "/run/wrappers";

  #systemd.tmpfiles.rules = [
  #  "d /run/wrappers 0755 root root -"
  #];

  #home-manager.useUserPackages = true;
  #home-manager.useGlobalPkgs = true;
  #home-manager.backupFileExtension = "backup";

  #i18n = {
  #  defaultLocale = "sv_SE.UTF-8";
  #  supportedLocales = [ "sv_SE.UTF-8/UTF-8" "en_US.UTF-8/UTF-8" ];
  #};
}
