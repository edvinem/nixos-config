{ config, pkgs, lib, hostname, ... }:

{
  home.file = {
    ".config/hypr/hyprstart.conf".source = lib.mkForce ../../hosts/raedonhost/dotfiles/hypr/hyprstart.conf;
  };


}
