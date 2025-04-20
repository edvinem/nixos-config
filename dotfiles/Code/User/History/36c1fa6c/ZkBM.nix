{ config, pkgs, ... }:

{
  programs.hyprland = {
    enable = true;
    xwayland.enable = true;
  };

  environment.sessionVariables.NIXOS_OZONE_WL = "1";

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
