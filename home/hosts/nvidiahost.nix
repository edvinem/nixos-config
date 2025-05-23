{ config, pkgs, lib, hostname, ... }:

{
    home.file = {
      ".config/Code/User/settings.json".source = ../../dotfiles/Code/User/settings.json;
      ".config/hypr/hyprland.conf".source = ../../dotfiles/hypr/hyprland.conf;
      ".config/hypr/keybinds.conf".source = ../../dotfiles/hypr/keybinds.conf;
      ".config/hypr/hyprpaper.conf".source = ../../dotfiles/hypr/hyprpaper.conf;
      ".config/hypr/hyprcolors.conf".source =  ../../dotfiles/hypr/hyprcolors.conf;
      ".config/rofi/custom.rasi".source = ../../dotfiles/rofi/custom.rasi;
      ".config/waybar/config".source =  ../../dotfiles/waybar/config;
      ".config/waybar/style.css.template".source = ../../dotfiles/waybar/style.css.template;
      ".config/vesktop/Base16.theme.css".source = ../../dotfiles/vesktop/Base16.theme.css;

    };

}
