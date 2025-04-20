{ config, pkgs, lib, ... }:

let
  # Load the raw Pywal-style JSON
  raw = builtins.fromJSON (builtins.readFile ../colors/red_waves.json);

  # Convert color0–15 to base00–0F
  base16Colors = {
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

  # Build the complete colorset with required extras
  finalColors = base16Colors // {
    slug = "red-waves";
    special = raw.special;
    alpha = raw.alpha;
    wallpaper = raw.wallpaper;
  };

  # Unfiltered full scheme
  unfilteredScheme = {
    name = "red-waves";
    scheme = "red-waves";
    colors = finalColors;
    slug = "red-waves"; # <-- Remove this manually
  };

  # Strip top-level slug (NOT colors.slug) and trace it
  redWavesScheme =
    builtins.trace
      (builtins.toJSON (lib.filterAttrs (k: _: k != "slug") unfilteredScheme))
      (lib.filterAttrs (k: _: k != "slug") unfilteredScheme);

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
