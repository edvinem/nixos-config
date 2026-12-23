{ inputs, pkgs, config, lib, ... }:
{
  home.username = "elliot";
  home.homeDirectory = lib.mkForce "/home/elliot";
  home.stateVersion = "25.11";

  home.file = {
    ".config/hypr/hyprpaper.conf".source = lib.mkForce ./dotfiles/hypr/hyprpaper.conf;
    ".config/hypr/hyprstart.conf".source = lib.mkForce ./dotfiles/hypr/hyprstart.conf;
    ".config/hypr/hyprmonitor.conf".source = lib.mkForce ./dotfiles/hypr/hyprmonitor.conf;
  };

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
    ../../home/desktop/hypr-qol.nix

    # Options
    ../../home/theme              # stylix + live theme presets (replaces options/stylix.nix here)
    ../../home/options/gaming.nix

   ];

  # Hyprland QoL layer, see home/desktop/hypr-qol.nix for the keybind cheat sheet
  desktop.hyprQol = {
    enable = true;
    monitorConfig = ./dotfiles/hypr/hyprmonitor.lua;
    blurVariant = "acrylic";   # also: frost, prism, haze | animated: aurora, water, drops…
    rotateMinutes = 0;         # e.g. 30 = new random wallpaper every 30 min
  };

  # Theme: default preset after rebuild. Switch live with SUPER SHIFT T / `theme`.
  # Built-ins: purple-bomb catppuccin tokyo-night rose-pine gruvbox nord kanagawa
  theme = {
    enable = true;
    preset = "purple-bomb";
  };
}
