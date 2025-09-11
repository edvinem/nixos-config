{ config, ... }: 

{
  home.file = {
    ".config/hypr/hyprpaper.conf".source = lib.mkForce ../../hosts/angmar/dotfiles/hypr/hyprpaper.conf;
    ".config/hypr/hyprcolors.conf".source = lib.mkForce ../../hosts/angmar/dotfiles/hypr/hyprcolors.conf;
  };

  home.sessionVariables = {
    PROMPT_HOST_ICON = "🕸️";
  };

  # Exempel override
  # programs.btop.enable = false;
}
