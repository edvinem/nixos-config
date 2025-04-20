{ config, pkgs, lib, ... }:

{
  programs.kitty = {
    enable = true;
    font.name = lib.mkForce "FiraCode Nerd Font";
    shellIntegration.enableZshIntegration = true;
    settings = {
      background_opacity = "0.9";
      confirm_os_window_close = false;
    };
  };
}
