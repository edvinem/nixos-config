{ lib, config, pkgs, ... }:

with lib;

let
  cfg = config.system.bootloader;

in {
  options.system.bootloader = {
    enable = mkEnableOption "Enable bootloader configuration";

    type = mkOption {
      type = types.enum [ "efi" "bios" "none" ];
      default = "efi";
      description = ''
        Bootloader type to use.

        Available options:
          - "efi"   – UEFI/OVMF boot (modern systems, requires EFI partition)
          - "bios"  – Legacy BIOS boot (older systems, MBR)
          - "none"  – No bootloader (for containers/specialized setups)
      '';
    };

    loader = mkOption {
      type = types.enum [ "systemd-boot" "grub" ];
      default = "systemd-boot";
      description = ''
        Which bootloader to use.

        Available options:
          - "systemd-boot"  – Simple UEFI bootloader (EFI only, recommended)
          - "grub"          – Traditional GRUB bootloader (works with both EFI and BIOS)
      '';
    };

    timeout = mkOption {
      type = types.int;
      default = 5;
      description = "Boot menu timeout in seconds. Set to 0 to skip menu.";
    };

    enableEditor = mkOption {
      type = types.bool;
      default = true;
      description = "Allow editing boot entries (disable for security on public machines).";
    };

    secureBoot = mkOption {
      type = types.bool;
      default = false;
      description = "Enable Secure Boot support (requires lanzaboote, EFI only).";
    };

    device = mkOption {
      type = types.nullOr types.str;
      default = null;
      example = "/dev/sda";
      description = ''
        Device to install GRUB on (BIOS mode only).
        For EFI, this is automatically handled.
        Example: "/dev/sda" for MBR installation.
      '';
    };
  };

  config = mkIf cfg.enable (mkMerge [
    # Common settings for all bootloaders
    {
      boot.loader.timeout = cfg.timeout;
    }

    # EFI with systemd-boot
    (mkIf (cfg.type == "efi" && cfg.loader == "systemd-boot") {
      boot.loader.systemd-boot = {
        enable = true;
        editor = cfg.enableEditor;
        configurationLimit = 10;  # Keep last 10 generations
        consoleMode = "auto";
      };
      boot.loader.efi.canTouchEfiVariables = true;
    })

    # EFI with GRUB
    (mkIf (cfg.type == "efi" && cfg.loader == "grub") {
      boot.loader.grub = {
        enable = true;
        efiSupport = true;
        efiInstallAsRemovable = false;  # Set to true for USB/removable media
        device = "nodev";  # Don't install to MBR in EFI mode
        useOSProber = true;  # Detect other OSes
      };
      boot.loader.efi.canTouchEfiVariables = true;
    })

    # BIOS with GRUB (only option for BIOS)
    (mkIf (cfg.type == "bios") {
      boot.loader.grub = {
        enable = true;
        efiSupport = false;
        device = mkDefault (
          if cfg.device != null 
          then cfg.device 
          else throw "system.bootloader.device must be set for BIOS mode (e.g., '/dev/sda')"
        );
        useOSProber = true;
      };
    })

    # Secure Boot (EFI only, requires lanzaboote)
    (mkIf (cfg.type == "efi" && cfg.secureBoot) {
      # Note: This requires adding lanzaboote to your flake inputs
      # and importing it as a module
      boot.lanzaboote = {
        enable = true;
        pkiBundle = "/etc/secureboot";
      };
      # Disable systemd-boot when using lanzaboote
      boot.loader.systemd-boot.enable = mkForce false;
    })

    # No bootloader (containers, etc.)
    (mkIf (cfg.type == "none") {
      boot.loader.grub.enable = mkForce false;
      boot.loader.systemd-boot.enable = mkForce false;
    })
  ]);
}