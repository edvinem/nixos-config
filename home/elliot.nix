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
      ".config/hypr/hyprstart.conf".source = ../dotfiles/hypr/hyprstart.conf;
      ".config/waybar/style.css".source =  ../dotfiles/waybar/style.css;
      ".config/waybar/config".source =  ../dotfiles/waybar/config;
      #".config/waybar/scripts/network.sh".source =  "../dotfiles/waybar/scripts/network.sh";
    };

    programs.git = {
      enable = true;
      userName = "Elliot Marcusson";
      userEmail = "git@emarcusson.se";
    };

    programs.vscode = {
      enable = true;
      package = pkgs.vscode;

      profiles.default = {
        userSettings = {
          "chat.editor.fontFamily" = "JetBrainsMono Nerd Font";
          "chat.editor.fontSize" = 16.0;
          "debug.console.fontFamily" = "JetBrainsMono Nerd Font";
          "debug.console.fontSize" = 16.0;
          "editor.fontFamily" = "JetBrainsMono Nerd Font";
          "editor.fontSize" = 16.0;
          "editor.inlayHints.fontFamily" = "JetBrainsMono Nerd Font";
          "editor.inlineSuggest.fontFamily" = "JetBrainsMono Nerd Font";
          "editor.minimap.enabled" = false;
          "editor.minimap.sectionHeaderFontSize" = 10.285714285714286;
          "explorer.confirmDelete" = false;
          "markdown.preview.fontFamily" = "DejaVu Sans";
          "markdown.preview.fontSize" = 16.0;
          "scm.inputFontFamily" = "JetBrainsMono Nerd Font";
          "scm.inputFontSize" = 14.857142857142858;
          "screencastMode.fontSize" = 64.0;
          "terminal.integrated.fontSize" = 16.0;
          "workbench.colorTheme" = "Stylix";
          "json.schemas" = [
            {
              fileMatch = [ "/.docx.json" ];
              url = "https://raw.githubusercontent.com/Mehdi-Verfaillie/docx/main/src/config/.docx.schema.json";
            }
          ];
          "settingsSync.keybindingsPerPlatform" = true;
          "settingsSync.ignoredExtensions" = [];
          "settingsSync.ignoredSettings" = [];
          "settingsSync.ignoredGlobals" = [];
          "settingsSync.enable" = true;
        };
        extensions = with pkgs.vscode-extensions; [
          #ms-vscode.vscode-typescript-next
          #eamodio.gitlens
          #usernamehw.errorlens
        ];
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
