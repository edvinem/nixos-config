{ config, options, lib, pkgs, ... }:

{
  #home.file.".mozilla/firefox/profiles.ini" = {
  #  source = ../dotfiles/firefox/profiles.ini;
  #  force = true;
  #};
  programs.firefox.enable = true;
  programs.firefox.profiles."kww4ax8k.default".extensions.force = true;
  programs.kitty = {
    enable = true;
    extraConfig = ''
      font_size 10.0
    '';

    settings = {

      enable_audio_bell = "no";
      remember_window_size = "no";
      window_margin_width = "10";
      confirm_os_window_close = "0";

      shell_integration = "disabled";
      editor = "nvim";
      allow_remote_control = "no";
      disable_ligatures = "never";

      kitty_mod = "ctrl+shift";
    };

    keybindings = {
      "kitty_mod+c" = "copy_to_clipboard";
      "ctrl+v" = "paste_from_clipboard";
      "kitty_mod+q" = "close_window";
      "kitty_mod+d" = "next_window";
      "kitty_mod+a" = "previous_window";
      "kitty_mod+w" = "move_window_forward";
      "kitty_mod+s" = "move_window_backward";
      "kitty_mod+z" = "new_tab";
      "kitty_mod+x" = "close_tab";
    };
  };


  stylix = lib.optionalAttrs (options.stylix ? overlays) {
    # stylix overlays clash with home-manager.useGlobalPkgs
    overlays.enable = false;
  } // {
    enable = true;
    autoEnable = true;
    enableReleaseChecks = true;


    image = ../../wallpapers/purple-bomb.png;
    base16Scheme = ../../colors/manual_purple-bomb.yaml;

    polarity = "either";

    targets = {
      firefox = {
        enable = true;
        profileNames = [ "kww4ax8k.default" ];
        colorTheme.enable = true;
        firefoxGnomeTheme.enable = true;
      };

      alacritty.enable = true;
      btop.enable = true;
      fzf.enable = true;
      gnome.enable = true;
      gtk.enable = true;
      helix.enable = true;
      kitty.enable = true;
      qt.enable = true;
      kde.enable = true;
      yazi.enable = true;
      rofi.enable = true;
      starship.enable = true;
      swaync.enable = true;
      tmux.enable = true;
      nixcord.enable = true;
      cava.enable = true;
      hyprland.enable = true;
      vim.enable = true;
      vscode.enable = true;
      waybar = {
        enable = true;
        #ddCss = true;
        enableCenterBackColors = true;
        
      };
      spotify-player.enable = true;
      vesktop.enable = true;
    };

    fonts = {
      emoji = {
        name = "Noto Color Emoji";
        package = pkgs.noto-fonts-color-emoji;
      };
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
      applications = 0.5;
      terminal = 0.5;
      desktop = 0.5;
      popups = 0.7;
    };

  };
}
