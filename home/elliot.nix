{ pkgs, lib, hmLib, hostname, ... }:

{
  config = {
    home.username = "elliot";
    home.homeDirectory = "/home/elliot";
    home.stateVersion = "23.11";

    programs.home-manager.enable = true;

    home.file = {
      #".config/Code/User/settings.json".source = lib.mkForce ../../dotfiles/Code/User/settings.json;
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

      userSettings = {
        "workbench.colorTheme" = "Stylix";
        "editor.minimap.enabled" = false;
        "explorer.confirmDelete" = false;
      };
    };

    programs.yazi = {
      enable = true;
      package = pkgs.yazi;
    };

    programs.btop = {
      enable = true;
    };

    programs.fzf = {
      enable = true;
      enableZshIntegration = true;
    };

    programs.vesktop = {
      enable = true;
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
      qt6ct
      zsh-powerlevel10k
      wofi
      home-manager
      vlc
      spotify
      discord
      waybar
      helix
      vesktop
      yazi
      tor-browser-bundle-bin
    ];

  };

  imports =
    let
      hostImports =
        if hostname == "lenovo" then [
          ./hosts/lenovo.nix
        ] else [
        ];
    in [
      ./zsh.nix
      ./stylix.nix
      ./hyprland.nix
    ] ++ hostImports;

  }
