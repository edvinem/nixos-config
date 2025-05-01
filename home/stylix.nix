{ config, pkgs, ... }:

{
  stylix = {
    enable = true;
    autoEnable = true;

    image = ../wallpapers/my-neighbor-totoro-sunflowers.png;
    base16Scheme = ../colors/my16my-neighbor-totoro-sunflowers.yaml;

    polarity = "dark";
    
    targets.firefox.profileNames = [ "default" ];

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
