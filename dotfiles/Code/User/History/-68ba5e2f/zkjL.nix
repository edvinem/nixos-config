{ config, pkgs, lib, ... }:

let
  redWavesPalette = builtins.fromJSON (builtins.readFile /nixos-config/colors/red_waves.json);
in
{
  stylix = {
    enable = true;

    image = /nixos-config/wallpapers/red_waves.png;

    base16Scheme = {
      name = "red-waves";
      colors = redWavesPalette;
    };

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

  # Optional: starship theme integration
  programs.starship.enable = true;

  # Optional: make sure ZSH prompt supports color
  programs.zsh.enable = true;
}
