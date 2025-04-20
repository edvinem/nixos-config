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
  };
}
