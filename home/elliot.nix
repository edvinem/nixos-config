{ pkgs, lib, hmLib, hostname, ... }:

{
  config = {
    home.username = "elliot";
    home.homeDirectory = "/home/elliot";
    home.stateVersion = "23.11";

    programs.home-manager.enable = true;

    home.file = {
      ".config/hypr/hyprland.conf".source = ../dotfiles/hypr/hyprland.conf;
      ".config/hypr/keybinds.conf".source = ../dotfiles/hypr/keybinds.conf;
      ".config/hypr/hyprpaper.conf".source = ../dotfiles/hypr/hyprpaper.conf;
      ".config/hypr/hyprcolors.conf".source =  ../dotfiles/hypr/hyprcolors.conf;
      ".config/waybar/config".source =  ../dotfiles/waybar/config;
    };

    programs.git = {
      enable = true;
      userName = "Elliot Marcusson";
      userEmail = "git@emarcusson.se";
    };

    programs.vscode = {
      enable = true;
      package = pkgs.vscode;
    };

    programs.yazi = {
      enable = true;
      package = pkgs.yazi;
    };

    programs.redshift = {
      enable = true;
      settings = {
        redshift = {
          temp-day = 5500;
          temp-night = 3500;
        };
        location = {
          provider = "manual";
          latitude = "59.3";
          longitude = "18.0";
        };
      };
    };


    programs.rofi = {
      enable = true;
      extraConfig = {
        modi = "drun,window,run";
        icon-theme = "Papirus-Dark";
        show-icons = true;
        terminal = "alacritty";
        drun-display-format = "{icon} {name}";
        location = 0;
        disable-history = false;
        sidebar-mode = false;
        display-drun = " ";
        display-run = " ";
        display-window = " ";
        kb-row-up = "Up,Control+k";
        kb-row-left = "Left,Control+h";
        kb-row-right = "Right,Control+l";
        kb-row-down = "Down,Control+j";
        kb-accept-entry = "Control+z,Control+y,Return,KP_Enter";
        kb-remove-to-eol = "";
        kb-move-char-back = "Control+b";
        kb-remove-char-back = "BackSpace";
        kb-move-char-forward = "Control+f";
        kb-mode-complete = "Control+o";
      };
    };

    home.packages = with pkgs; [
      zoxide
      fzf
      zsh-powerlevel10k
      wofi
      home-manager
      vlc
      spotify
      spotify-player
      discord
      waybar
      vesktop
      redshift
      yazi
      tor-browser-bundle-bin
    ];

  };

  imports =
    let
      hostImports =
        if hostname == "lenovo" then [
          ./hosts/lenovo.nix
        ] else if hostname == "nvidiahost" then [
          ./hosts/nvidiahost.nix
        ] else [];
    in [
      ./zsh.nix
      ./kitty.nix
      ./stylix.nix
      ./firefox.nix
      ./dolphin.nix
      ./hyprland.nix
    ] ++ hostImports;

  }
