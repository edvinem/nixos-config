{ config, pkgs, lib, ... }:

{
  programs.kitty = {
    enable = true;
    font.name = lib.mkForce "FiraCode Nerd Font";
    shellIntegration.enableZshIntegration = true;
    settings = {
      confirm_os_window_close = false;
    };
    extraConfig = builtins.readFile ../dotfiles/kitty/kitty.conf;
  };
}
