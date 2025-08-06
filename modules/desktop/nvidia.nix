{ lib, config, pkgs, ... }:

with lib;

{
  options.hardware.nvidia.enable = mkEnableOption "Enable NVIDIA proprietary driver configuration (Wayland compatible).";

  config = mkIf config.hardware.nvidia.enable {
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
      open = false;
      nvidiaSettings = true;
      package = config.boot.kernelPackages.nvidiaPackages.beta;
    };

    hardware.graphics = {
      enable = true;
      enable32Bit = true;
    };

    boot.kernelParams = [
      "nvidia_drm.modeset=1"
      "nvidia-drm.fbdev=1"
    ];

    boot.kernelModules = [
      "nvidia"
      "nvidia_modeset"
      "nvidia_uvm"
      "nvidia_drm"
    ];

    boot.extraModulePackages = [ config.boot.kernelPackages.nvidiaPackages.beta ];
  };
}
