{ lib, config, pkgs, ... }:

with lib;

let
  cfg = config.desktop.nvidia;
in
{
  options.desktop.nvidia = {
    enable = mkEnableOption "Enable NVIDIA proprietary driver configuration (Wayland compatible).";

    branch = mkOption {
      type = types.enum [ "stable" "production" "latest" "beta" ];
      default = "stable";
      description = ''
        Driver branch from `kernelPackages.nvidiaPackages`. "beta" is not always the
        newest: check with `nix eval` before switching (it was 595 while stable was 620).
      '';
    };

    open = mkOption {
      type = types.bool;
      default = true;
      description = "Open kernel modules. Recommended by NVIDIA for Turing (RTX 20) and newer.";
    };
  };

  config = mkIf cfg.enable {
    # Selects the driver, also for Wayland. Leave services.xserver.enable alone: it brings in
    # LightDM, which replaces the tty1 autologin and cannot start without the card (Hyper-V).
    services.xserver.videoDrivers = [ "nvidia" ];

    # Only when the driver found a card. The same disk also boots as a Hyper-V VM, where these
    # would point Hyprland at a GPU that is not there.
    environment.extraInit = ''
      if [ -e /proc/driver/nvidia/version ]; then
        export __GLX_VENDOR_LIBRARY_NAME=nvidia
        export LIBVA_DRIVER_NAME=nvidia
        export GBM_BACKEND=nvidia-drm
        export XDG_SESSION_TYPE=wayland
        export __GL_GSYNC_ALLOWED=0
        export __GL_VRR_ALLOWED=0
      fi
    '';

    environment.variables = {
      WLR_NO_HARDWARE_CURSORS = "1";
      WLR_RENDERER_ALLOW_SOFTWARE = "1";
    };

    hardware.nvidia = {
      modesetting.enable = true;
      powerManagement.enable = true;
      powerManagement.finegrained = false;
      open = cfg.open;
      nvidiaSettings = true;
      package = config.boot.kernelPackages.nvidiaPackages.${cfg.branch};
    };

    hardware.graphics = {
      enable = true;
      enable32Bit = true;
    };

    boot.kernelParams = [
      "nvidia_drm.modeset=1"
      "nvidia-drm.fbdev=1"
    ];

    # The NixOS nvidia module already installs the matching kernel modules.
    boot.kernelModules = [
      "nvidia"
      "nvidia_modeset"
      "nvidia_uvm"
      "nvidia_drm"
    ];
  };
}
