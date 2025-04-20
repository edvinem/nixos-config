{ config, pkgs, lib, ... }:

{
  home.file.".config/kitty/kitty.conf".source = ../dotfiles/kitty/kityy.conf;

  programs.kitty = {
    enable = true;
    font.name = lib.mkForce "FiraCode Nerd Font";
    shellIntegration.enableZshIntegration = true;
    settings = {
      confirm_os_window_close = false;
    };
  };
}
