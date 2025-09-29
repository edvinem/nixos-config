{ config, ... }: 

{
  # Base Config
  imports = [ ../../home/elliot.nix ];

  home.file = {
    ".config/hypr/hyprpaper.conf".source = lib.mkForce dotfiles/hypr/hyprpaper.conf;
    ".config/hypr/hyprcolors.conf".source = lib.mkForce dotfiles/hypr/hyprcolors.conf;
    ".config/hypr/hyprstart.conf".source = lib.mkForce dotfiles/hypr/hyprstart.conf  ;
  };

  home.sessionVariables = {
    PROMPT_HOST_ICON = "🕸️";
  };

  # Exempel override
  # programs.btop.enable = false;
}
