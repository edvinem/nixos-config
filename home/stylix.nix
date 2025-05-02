{ config, pkgs, ... }:

{
  stylix = {
    enable = true;
    autoEnable = true;

    image = ../wallpapers/purple-bomb.png;
    base16Scheme = ../colors/flavours_purple-bomb.yaml;

    polarity = "dark";

    targets = {
      #alacritty.enable = true;
      firefox.enable = false;
      btop.enable = true;
      #dconf.enable = true;
      fzf.enable = true;
      gnome.enable = true;
      #gnomeTerminal.enable = true;
      gtk.enable = true;
      helix.enable = true;
      kitty.enable = true;
      qt.enable = true;
      rofi.enable = true;
      starship.enable = true;
      swaync.enable = true;
      tmux.enable = true;
      nixcord.enable = true;
      cava.enable = true;
      hyprland.enable = true;
      vim.enable = true;
      vscode.enable = true;
      waybar.enable = true;
      #xresources.enable = true;
      #zathura.enable = true;
    };

    fonts = {
      monospace = {
        name = "JetBrainsMono Nerd Font";
        package = pkgs.nerd-fonts.jetbrains-mono;
      };
      sizes = {
        applications = 12;
        desktop = 10;
        popups = 10;
        terminal = 12;
      };
    };

    cursor = {
      name = "Bibata-Modern-Ice";
      package = pkgs.bibata-cursors;
      size = 24;
    };

    imageScalingMode = "fill";
    opacity = {
      applications = 0.95;
      terminal = 0.9;
      desktop = 1.0;
      popups = 0.95;
    };
  };
}
