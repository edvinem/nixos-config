{ config, pkgs, ... }:

{
  programs.hyprland = {
    enable = true;
    xwayland.enable = true;
  };

  environment.sessionVariables.NIXOS_OZONE_WL = "1";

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


  systemd.user.services.hyprpaper = {
    Unit = {
      Description = "Hyprpaper wallpaper service";
      After = [ "graphical-session.target" ];
    };

    Service = {
      ExecStart = "${pkgs.hyprpaper}/bin/hyprpaper";
      Restart = "on-failure";
    };

    Install = {
      WantedBy = [ "graphical-session.target" ];
    };
  };
}


programs.hyprland.enable = true;

home.sessionVariables = {
  XDG_SESSION_TYPE = "wayland";
  XDG_CURRENT_DESKTOP = "Hyprland";
  NIXOS_OZONE_WL = "1";
};

systemd.user.services.hyprpaper = {
  Unit = {
    Description = "Hyprpaper wallpaper service";
    After = [ "graphical-session.target" ];
  };

  Service = {
    ExecStart = "${pkgs.hyprpaper}/bin/hyprpaper";
    Restart = "on-failure";
  };

  Install = {
    WantedBy = [ "graphical-session.target" ];
  };
};
