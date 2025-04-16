{ config, pkgs, ... }:

{
  home.username = "elliot";
  home.homeDirectory = "/home/elliot";
  home.stateVersion = "23.11";

  programs.home-manager.enable = true;

  stylix.targets.firefox.profileNames = [ "default" ];

  home.sessionVariables = {
    XDG_SESSION_TYPE = "wayland";
    XDG_CURRENT_DESKTOP = "Hyprland";
    NIXOS_OZONE_WL = "1";
  };

  # Dotfiles
  home.file.".config/hypr/hyprland.conf".source = ./dotfiles/hypr/hyprland.conf;
  home.file.".config/hypr/hyprpaper.conf".source = ./dotfiles/hypr/hyprpaper.conf;
  home.file.".config/hypr/keybinds.conf".source = ./dotfiles/hypr/keybinds.conf;
  home.file.".p10k.zsh".source = ./dotfiles/zsh/.p10k.zsh;

  home.packages = with pkgs; [
    zoxide
    fzf
    zsh-powerlevel10k
  ];

  # Kitty terminal
  programs.kitty = {
    enable = true;
    font.name = "FiraCode Nerd Font";
    shellIntegration.enableZshIntegration = true;
  };

  # Wallpaper fix: run hyprpaper automatically
  systemd.user.services.hyprpaper = {
    Unit = {
      Description = "Hyprpaper wallpaper service";
      After = [ "graphical-session.target" ];
    };

    Service = {
      ExecStart = "${pkgs.hyprpaper}/bin/hyprpaper";
      Restart = "on-failure";
    };

    Install = {
      WantedBy = [ "graphical-session.target" ];
    };
  };

  # Git config
  programs.git = {
    enable = true;
    userName = "Elliot Marcusson";
    userEmail = "git@emarcusson.se";
  };

  programs.firefox.enable = true;
}
