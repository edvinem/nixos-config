{ lib, config, pkgs, ... }:
with lib;
{
  options.desktop.hyprland.enable = mkEnableOption "Enable Hyprland window manager with portal and XWayland.";
  
  config = mkIf config.desktop.hyprland.enable {
    programs.hyprland = {
      enable = true;
      xwayland.enable = true;
    };
    
    # Enable display manager for login
    #services.displayManager.sddm = {
    #  enable = true;
    #  wayland.enable = true;
    #};
    
    #services.displayManager.enable = false; 

    # Set Hyprland as default session
    #services.displayManager.defaultSession = "hyprland";
    
    # Enable xdg portal
    xdg.portal.enable = true;
    xdg.portal.extraPortals = [ pkgs.xdg-desktop-portal-hyprland ];
    xdg.portal.config.common.default = "*";
    
    # VirtualBox compatibility - software rendering fallback
    environment.variables = {
      WLR_NO_HARDWARE_CURSORS = "1";  # Fixes cursor issues in VMs
      WLR_RENDERER_ALLOW_SOFTWARE = "1";  # Allow software rendering
    };
    
    environment.systemPackages = with pkgs; [
      # Wayland essentials
      wayland
      xwayland
      
      # Portal backends
      xdg-desktop-portal-hyprland
      xdg-desktop-portal-gtk
     
    ];
  };
}

