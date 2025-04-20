{ config, pkgs, ... }:

{
  programs.hyprland = {
    enable = true;
    xwayland.enable = true;
  };



  # Fix för electron-appar (behåll detta även om det också finns i home)
  environment.sessionVariables.NIXOS_OZONE_WL = "1";
}
