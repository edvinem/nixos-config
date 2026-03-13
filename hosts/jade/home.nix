{ inputs, pkgs, config, lib, ... }:
{
  home.username = "elliot";
  home.homeDirectory = lib.mkForce "/home/elliot";
  home.stateVersion = "25.11";

  home.file = {
    #".config/hypr/hyprpaper.conf".source = lib.mkForce ./dotfiles/hypr/hyprpaper.conf;
    #".config/hypr/hyprstart.conf".source = lib.mkForce ./dotfiles/hypr/hyprstart.conf;
    #".config/hypr/hyprcolors.conf".source = lib.mkForce ./dotfiles/hypr/hyprcolors.conf;
  };

  stylix = {
    image = lib.mkForce ../../wallpapers/field.jpeg;
  };

  services.hypridle.settings.listeners = lib.mkForce [
    {
      timeout = 300;
      on-timeout = "bash -c 'if [ \"$(cat /sys/class/power_supply/AC/online)\" = \"1\" ]; then exit 0; fi; hyprctl dispatch dpms off'";
      on-resume = "hyprctl dispatch dpms on";
    }
  ];

  imports = [
    # Core
    ../../home/cli/core.nix
    ../../home/cli/zsh.nix
    ../../home/cli/git.nix

    # Desktop
    ../../home/desktop/dotfiles.nix
    ../../home/desktop/hyprland.nix
    ../../home/desktop/packages.nix
    ../../home/desktop/programs.nix
    ../../home/desktop/vscode.nix

    # Options
    ../../home/options/stylix.nix
  ];
}



