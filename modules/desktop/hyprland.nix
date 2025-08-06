{ lib, config, pkgs, ... }:

with lib;

{
  options.desktop.hyprland.enable = mkEnableOption "Enable Hyprland window manager with portal and XWayland.";

  config = mkIf config.desktop.hyprland.enable {
    programs.hyprland = {
      enable = true;
      xwayland.enable = true;
    };

    # genable xdg portal
    xdg.portal.enable = true;
    xdg.portal.extraPortals = [ pkgs.xdg-desktop-portal-hyprland ];
  };
}