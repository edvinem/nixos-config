{ config, lib, ... }: 

{
  # Base Config
  imports = [ ../../home/elliot.nix ];
  
  # Override specific configs for topaz
  home.file = {
    ".config/hypr/hyprcolors.conf".source = lib.mkForce ../../dotfiles/hypr/hyprcolors.conf;
    ".config/hypr/hyprstart.conf".source = lib.mkForce ../../dotfiles/hypr/hyprstart.conf;
  };
  
  home.sessionVariables = {
    PROMPT_HOST_ICON = "💎";  # Changed from spider web since this is topaz
  };
  
  # Example overrides for VM
  # programs.btop.enable = false;
}
