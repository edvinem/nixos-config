let
  raw = builtins.fromJSON (builtins.readFile ../colors/red_waves.json);
  redWavesScheme = {
    name = "red-waves";
    slug = "red-waves";
    colors = raw.colors // {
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
  programs.zsh.enable = true;
}
