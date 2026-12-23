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
    services.xserver.enable = true;
    services.xserver.videoDrivers = [ "nvidia" ];

    environment.variables = {
      __GLX_VENDOR_LIBRARY_NAME = "nvidia";
      LIBVA_DRIVER_NAME = "nvidia";
      WLR_NO_HARDWARE_CURSORS = "1";
      XDG_SESSION_TYPE = "wayland";
      GBM_BACKEND = "nvidia-drm";
      __GL_GSYNC_ALLOWED = "0";
      __GL_VRR_ALLOWED = "0";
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
