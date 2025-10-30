{ lib, config, pkgs, ... }:

with lib;

{
  options.desktop.gnome = {
    enable = mkEnableOption "Enable GNOME Desktop Environment";

    excludePackages = mkOption {
      type = types.listOf types.package;
      default = [];
      example = literalExpression ''
        with pkgs; [
          gnome-tour
          epiphany
          geary
          gnome-music
          gnome-maps
        ]
      '';
      description = ''
        List of GNOME packages to exclude from the default installation.
        Useful for removing unwanted applications.
      '';
    };

    enableGDM = mkOption {
      type = types.bool;
      default = true;
      description = "Enable GDM display manager (disable for manual login or other DM)";
    };

    enableWayland = mkOption {
      type = types.bool;
      default = true;
      description = "Enable Wayland session (disable to use X11 only)";
    };

    enableXorg = mkOption {
      type = types.bool;
      default = true;
      description = "Enable Xorg session as fallback";
    };

    useGnomeKeyringSSH = mkOption {
      type = types.bool;
      default = false;  # Changed to false for better default
      description = "Use GNOME Keyring for SSH agent (disables programs.ssh.startAgent)";
    };

    enableFileIndexing = mkOption {
      type = types.bool;
      default = false;
      description = "Enable Tracker/TinySPARQL file indexing (can be resource-intensive)";
    };

    favoriteApps = mkOption {
      type = types.listOf types.str;
      default = [];
      example = [ "org.gnome.Nautilus.desktop" "firefox.desktop" "org.gnome.Console.desktop" ];
      description = "List of favorite applications to show in the dash";
    };
  };

  config = mkIf config.desktop.gnome.enable {
    # Enable GNOME Desktop Environment
    services.xserver = {
      enable = true;
      desktopManager.gnome.enable = true;
      
      # Enable display manager
      displayManager.gdm = mkIf config.desktop.gnome.enableGDM {
        enable = true;
        wayland = config.desktop.gnome.enableWayland;
      };
    };

    # Disable display manager if requested
    services.displayManager.enable = mkIf (!config.desktop.gnome.enableGDM) false;

    # Set GNOME as default session
    services.displayManager.defaultSession = if config.desktop.gnome.enableWayland 
      then "gnome" 
      else "gnome-xorg";

    # Exclude unwanted GNOME packages
    environment.gnome.excludePackages = config.desktop.gnome.excludePackages;

    # Enable xdg portal for GNOME
    xdg.portal = {
      enable = true;
      extraPortals = [ pkgs.xdg-desktop-portal-gnome ];
      config.common.default = "gnome";
    };

    # VirtualBox compatibility - software rendering fallback
    environment.variables = {
      # Wayland compatibility
      NIXOS_OZONE_WL = "1";  # Enable Wayland for Electron apps
    };

    # Essential GNOME packages and tools
    environment.systemPackages = with pkgs; [
      # GNOME essentials
      gnome-tweaks
      gnome-extension-manager
      
      # Portal backends
      xdg-desktop-portal-gnome
      xdg-desktop-portal-gtk

      # Additional utilities
      dconf-editor
      
      # Wayland tools (if enabled)
    ] ++ (if config.desktop.gnome.enableWayland then [
      wl-clipboard
      wayland-utils
    ] else []);

    # SSH Agent configuration - use standard ssh-agent when GNOME Keyring SSH is disabled
    programs.ssh.startAgent = mkIf (!config.desktop.gnome.useGnomeKeyringSSH) true;

    # Enable common GNOME services
    services.gnome = {
      gnome-keyring.enable = true;
      gnome-settings-daemon.enable = true;
    };

    # Configure PAM to control gnome-keyring SSH component
    security.pam.services = mkIf config.desktop.gnome.useGnomeKeyringSSH {
      login.enableGnomeKeyring = true;
      gdm.enableGnomeKeyring = true;
      gdm-password.enableGnomeKeyring = true;
    };

    # Explicitly disable gnome-keyring SSH component when not wanted
    # This prevents it from setting SSH_AUTH_SOCK
    systemd.user.services."gnome-keyring-ssh" = mkIf (!config.desktop.gnome.useGnomeKeyringSSH) {
      enable = false;
    };

    # Alternative: use environment variable to disable SSH component
    environment.sessionVariables = mkIf (!config.desktop.gnome.useGnomeKeyringSSH) {
      # Prevent gnome-keyring from starting SSH component
      GNOME_KEYRING_CONTROL = "";
    };

    # File indexing (Tracker/TinySPARQL) - disable by default for performance
    # Use mkForce to override GNOME's default enabling of this service
    services.gnome.tinysparql.enable = mkForce config.desktop.gnome.enableFileIndexing;

    # Enable GVfs for virtual filesystems (trash, network shares, etc.)
    services.gvfs.enable = true;

    # Enable thumbnailing service
    services.tumbler.enable = true;

    # Configure dconf settings for favorite apps if specified
    programs.dconf.enable = true;
    programs.dconf.profiles.user.databases = mkIf (config.desktop.gnome.favoriteApps != []) [{
      settings = {
        "org/gnome/shell" = {
          favorite-apps = config.desktop.gnome.favoriteApps;
        };
      };
    }];

    # Enable power management for laptops
    services.upower.enable = true;

    # Enable colord for color management
    services.colord.enable = true;
  };
}