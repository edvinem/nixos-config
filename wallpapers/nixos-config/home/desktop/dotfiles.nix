{ pkgs, lib, ... }:

{
  home.file = {
    ".config/hypr/hyprland.conf".source = ../../dotfiles/hypr/hyprland.conf;
    ".config/hypr/keybinds.conf".source = ../../dotfiles/hypr/keybinds.conf;
    ".config/hypr/hyprpaper.conf".source = ../../dotfiles/hypr/hyprpaper.conf;
    ".config/hypr/hyprcolors.conf".source = ../../dotfiles/hypr/hyprcolors.conf;
    ".config/hypr/hyprmonitor.conf".source = ../../dotfiles/hypr/hyprmonitor.conf;
    ".config/hypr/hyprstart.conf".source = ../../dotfiles/hypr/hyprstart.conf;
    ".config/waybar/style.css".source = ../../dotfiles/waybar/style.css;
    ".config/waybar/config".source = ../../dotfiles/waybar/config;
  };
}
