{ config, pkgs, lib, ... }:

{
  home.file.".config/kitty/kitty.conf".source = ../dotfiles/kitty/kityy.conf;
}
