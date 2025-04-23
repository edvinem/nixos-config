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

  services.mullvad-vpn.enable = true;

}
