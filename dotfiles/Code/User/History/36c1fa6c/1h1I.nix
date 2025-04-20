{ pkgs, lib, ... }:

{
  config = {
    programs.hyprland = {
      enable = true;
      xwayland.enable = true;
    };

    home.sessionVariables = {
      XDG_SESSION_TYPE = "wayland";
      XDG_CURRENT_DESKTOP = "Hyprland";
      NIXOS_OZONE_WL = "1";
    };

    home.file.".config/hypr/hyprland.conf".source = ../dotfiles/hypr/hyprland.conf;
    home.file.".config/hypr/hyprpaper.conf".source = ../dotfiles/hypr/hyprpaper.conf;
    home.file.".config/hypr/keybinds.conf".source = ../dotfiles/hypr/keybinds.conf;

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

    services.hypridle = {
      enable = true;
      settings = {
        lock_cmd = "hyprlock";
        before_sleep_cmd = "loginctl lock-session";
        after_sleep_cmd = "hyprctl dispatch dpms on";
        listeners = [
          {
            timeout = 300;
            on-timeout = "hyprctl dispatch dpms off";
            on-resume = "hyprctl dispatch dpms on";
          }
        ];
      };
    };
  };
}
