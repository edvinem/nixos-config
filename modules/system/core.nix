{ lib, config, pkgs, ... }:

with lib;

let
  kernelPackages =
    if config.system.kernel.flavor == "latest" then pkgs.linuxPackages_latest else
    if config.system.kernel.flavor == "zen" then pkgs.linuxPackages_zen else
    if config.system.kernel.flavor == "hardened" then pkgs.linuxPackages_hardened else
    pkgs.linuxPackages;

in {
  options.system.core = {
    enable = mkEnableOption "Enable core system defaults (timezone, CPU governor, etc).";

    cpuGovernor = mkOption {
      type = types.str;
      default = "performance";
      description = ''
        CPU frequency governor mode.

        Available options:
          - "performance"   – always run at max
          - "powersave"     – always run slow
          - "ondemand"      – scale when needed
          - "conservative"  – like ondemand but slower ramp up
          - "schedutil"     – modern dynamic scaling
      '';
    };
  };

  options.system.kernel.flavor = mkOption {
    type = types.str;
    default = "default";
    description = ''
      Kernel flavor to use: "default" | "latest" | "zen" | "hardened"
    '';
  };

  config = mkIf config.system.core.enable {
    # Time
    time.timeZone = "Europe/Stockholm";

    # Performance
    powerManagement.cpuFreqGovernor = config.system.core.cpuGovernor;

    # Misc
    nix.settings.experimental-features = [ "nix-command" "flakes" ];
    nixpkgs.config.allowUnfree = true;
    networking.networkmanager.enable = true;
    hardware.enableRedistributableFirmware = true;
    
    # Locale
    i18n.defaultLocale = "sv_SE.UTF-8";
    i18n.extraLocaleSettings = {
      LC_ADDRESS = "sv_SE.UTF-8";
      LC_IDENTIFICATION = "sv_SE.UTF-8";
      LC_MEASUREMENT = "sv_SE.UTF-8";
      LC_MONETARY = "sv_SE.UTF-8";
      LC_NAME = "sv_SE.UTF-8";
      LC_NUMERIC = "sv_SE.UTF-8";
      LC_PAPER = "sv_SE.UTF-8";
      LC_TELEPHONE = "sv_SE.UTF-8";
      LC_TIME = "sv_SE.UTF-8";
    };

    # Sec
    security.sudo.enable = true;
    security.polkit.enable = true;
    services.dbus.enable = true;

    # QT Theme
    qt = {
      enable = true;
      platformTheme = "qt5ct";
      style = "kvantum";
    };

    boot.kernelPackages = lib.mkForce (
      if config.system.kernel.flavor == "zen" then
        pkgs.linuxPackagesFor (
          pkgs.linux_zen.override {
            ignoreConfigErrors = true;
          }
        )
      else if config.system.kernel.flavor == "latest" then
        pkgs.linuxPackages_latest
      else if config.system.kernel.flavor == "hardened" then
        pkgs.linuxPackages_hardened
      else
        pkgs.linuxPackages
    );

    boot.kernelPatches = lib.mkIf
      (config.system.kernel.flavor == "zen") [{
        name = "disable-kernel-rust";
        patch = null;
        extraConfig = "RUST n";
      }];


  };
}
