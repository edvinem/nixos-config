{ config, pkgs, lib, ... }:

let
  raw = builtins.fromJSON (builtins.readFile ../colors/red_waves.json);

  # Convert color0–15 → base00–0F
  colorMap = {
    base00 = raw.colors.color0;
    base01 = raw.colors.color1;
    base02 = raw.colors.color2;
    base03 = raw.colors.color3;
    base04 = raw.colors.color4;
    base05 = raw.colors.color5;
    base06 = raw.colors.color6;
    base07 = raw.colors.color7;
    base08 = raw.colors.color8;
    base09 = raw.colors.color9;
    base0A = raw.colors.color10;
    base0B = raw.colors.color11;
    base0C = raw.colors.color12;
    base0D = raw.colors.color13;
    base0E = raw.colors.color14;
    base0F = raw.colors.color15;
  };

  trace "Stylix base16Scheme:" redWavesScheme


  # Final theme object
  redWavesScheme = {
    name = "red-waves";
    scheme = "red-waves";
    colors = colorMap // {
      slug = "red-waves";                  # ✅ required by Stylix/base16.nix
      special = raw.special;
      alpha = raw.alpha;
      wallpaper = raw.wallpaper;
    };
  };

in {
  stylix = {
    enable = true;
    image = /nixos-config/wallpapers/red_waves.png;
    base16Scheme = redWavesScheme;

    fonts = {
      monospace = {
        package = pkgs.nerdfonts.override { fonts = [ "FiraCode" ]; };
        name = "FiraCode Nerd Font";
      };
      sansSerif = {
        package = pkgs.noto-fonts;
        name = "Noto Sans";
      };
      serif = {
        package = pkgs.noto-fonts;
        name = "Noto Serif";
      };
      emoji = {
        package = pkgs.noto-fonts-emoji;
        name = "Noto Color Emoji";
      };
    };

    cursor = {
      package = pkgs.vanilla-dmz;
      name = "Vanilla-DMZ";
    };

    opacity = {
      terminal = 0.8;
      popups = 0.95;
      applications = 1.0;
    };
  };

  programs.starship.enable = true;
}
