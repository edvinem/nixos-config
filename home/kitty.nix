{ config, pkgs, lib, ... }:

{
  programs.kitty = {
    enable = true;
    #font.name = lib.mkForce "FiraCode Nerd Font";
    shellIntegration.enableZshIntegration = true;
    extraConfig = builtins.readFile ../dotfiles/kitty/kitty.conf;
  };

}
