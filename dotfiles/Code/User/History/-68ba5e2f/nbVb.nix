{ config, pkgs, lib, ... }:

let
  raw = builtins.fromJSON (builtins.readFile ../colors/red_waves.json);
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
  redWavesScheme = {
    name = "red-waves";
    scheme = "red-waves"; # Top-level
    colors = colorMap // {
      slug = "red-waves"; # Correct location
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

    # fonts, cursor, opacity, etc...
  };
}
