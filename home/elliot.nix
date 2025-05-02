{ pkgs, lib, hmLib, hostname, ... }:

{
  config = {
    home.username = "elliot";
    home.homeDirectory = "/home/elliot";
    home.stateVersion = "23.11";

    programs.home-manager.enable = true;

    home.file = {
      ".config/Code/User/settings.json".source = ../dotfiles/Code/User/settings.json;
      ".config/hypr/hyprland.conf".source = ../dotfiles/hypr/hyprland.conf;
      ".config/hypr/keybinds.conf".source = ../dotfiles/hypr/keybinds.conf;
      ".config/hypr/hyprpaper.conf".source = ../dotfiles/hypr/hyprpaper.conf;
      ".config/hypr/hyprcolors.conf".source =  ../dotfiles/hypr/hyprcolors.conf;
      #".config/rofi/config.rasi".source = ../dotfiles/rofi/config.rasi;
      #".config/rofi/theme.rasi".source = ../dotfiles/rofi/theme.rasi;
    };

    programs.git = {
      enable = true;
      userName = "Elliot Marcusson";
      userEmail = "git@emarcusson.se";
    };

    #programs.rofi = {
    #  enable = true;
    #  #theme = "../dotfiles/rofi/theme.rasi";
    #};

    home.packages = with pkgs; [
      zoxide
      fzf
      zsh-powerlevel10k
      rofi
      home-manager
      spotify
      vlc
      steam
      vencord
      sops
      loupe
    ];
  };

  imports =
    let
      hostImports = if hostname == "lenovo" then [
        ./hosts/lenovo.nix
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
