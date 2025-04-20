{
  stylix = {
    enable = true;
    autoEnable = true;

    image = /absolute/path/to/image.jpg;
    base16Scheme = /absolute/path/to/generated-scheme.yaml;

    polarity = "dark"; # Options: "dark", "light", or "either"

    fonts = {
      serif = {
        name = "DejaVu Serif";
        package = pkgs.dejavu_fonts;
      };
      sansSerif = {
        name = "DejaVu Sans";
        package = pkgs.dejavu_fonts;
      };
      monospace = {
        name = "DejaVu Sans Mono";
        package = pkgs.dejavu_fonts;
      };
      emoji = {
        name = "Noto Color Emoji";
        package = pkgs.noto-fonts-emoji;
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

    imageScalingMode = "fill"; # Options: "stretch", "fill", "fit", "center", "tile"

    opacity = {
      applications = 0.95;
      terminal = 0.9;
      desktop = 1.0;
      popups = 0.95;
    };

    homeManagerIntegration = {
      autoImport = true;
      followSystem = true;
    };
  };
}
