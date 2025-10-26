{ config, pkgs, inputs, ... }: 

{
  ### TOPAZ ###
  # Server host. no EFI (grub).
  # No Desktop.

  ### SYSTEM ###
  networking.hostName = "topaz";
  system.stateVersion = "25.11";
  system.nixos.tags = [ "topaz-init" ];

  ### USER ###
  users.users.nixuser = {
    isNormalUser = true;
    home = "/home/nixuser";
    description = "";
    shell = pkgs.zsh;
    group = "nixuser";
    extraGroups = [ "wheel" "networkmanager" ];
  };
  users.groups.nixuser = {};

  ### MISC ###
  programs.zsh.enable = true;
  
  ### MODULES ###
  system.core.enable = true;
  system.core.cpuGovernor = "schedutil";
  system.kernel.flavor = "hardened";
  system.bootloader = {
    enable = true;
    type = "bios"; # "efi" or "bios" or "none"
    device = "/dev/sda"; # Required for "bios" type
    loader = "grub"; # "systemd-boot" or "grub" (bios only)
    secureBoot = true;
    timeout = 0;  # Autoboot when secure
    enableEditor = false;
  };
  system.keyboard.enable = true;
  system.sound.enable = false;
  system.autoLogin.enable = false;
  system.loginMessage = {
    enable = true;
    showSystemInfo = true;
    showSecurityStatus = true;
    showLastLogins = true;
    showActiveUsers = true;
  };

  desktop.gnome = {
    enable = true;
    enableGDM = true;
    enableWayland = true;
    enableXorg = true;  # Keep X11 fallback
    enableFileIndexing = false;  # Disable for better performance 

    excludePackages = with pkgs; [
      gnome-tour
      epiphany        # GNOME Web browser
      geary           # Email client
      gnome-music
      gnome-maps
      gnome-weather
      gnome-contacts
      gnome-clocks
      simple-scan
      totem           # Video player
      cheese          # Webcam app
    ];

  };

  networking.mullvad.enable = true;
  networking.deluge.enable = false;
  networking.tailscale = {
    enable = true;
    useSops = true;
    sopsFile = ../../secrets/topaz/secrets.yaml;
    useRoutingFeatures = "both";
    extraUpFlags = [
      "--advertise-exit-node"
      "--advertise-routes=10.10.30.0/24"
      "--accept-routes"
      "--ssh"
    ];
    openFirewall = true;
    checkReversePathFilter = true;
  };
  networking.ssh = {
    enable = false;
    port = 22; 
    allowTcpForwarding = true; # Needed for VS Code Remote
    hostKeyType = "ed25519"; # or "rsa" or "both"
    enableFail2ban = true; 
    allowedUsers = [ "nixuser" ];
    userKeys.nixuser = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIKfMZoktSO9+muYW59Xc5MGIvXJVXDC+MBByKEaGYyu4 windowsuser@raedonhost"
    ];
  };

  security.fail2ban = {
    enable = true;
    sshPort = 22;  # Must match
    maxRetry = 3;
    banTime = 3600;  # 1 hour
    findTime = 600;  # 10 minutes
    whitelistIPs = [ ];
  };
  security.firewall = {
    enable = true;
    strictOutput = false;
    sshPort = 22;
    sshRateLimit = true;
    trustedIPs = [
      "100.64.0.0/10"  # Tailscale CGNAT range - trusted network
    ];
    allowedInputTCPPorts = [ ];
    allowedInputUDPPorts = [ ];
    enableForwarding = true;  # Enable for Tailscale subnet routing
    allowedForwardTCPPorts = [ ];  # Add specific ports if needed
    allowedForwardUDPPorts = [ ];  # Add specific ports if needed
    logLevel = "dropped";
  };
  security.apparmor.enable = true;

  packages.packages.enable = true;
  packages.sec-tools.enable = false;
  packages.hax-tools.enable = false;
  packages.vm-tools.enable = true;
  packages.server-tools = {
    enable = true;
    enableVSCodeServer = true;
    vscodeServerEnableFHS = true;
    enableDevelopmentTools = false; # Def true
    enableContainers = true;
  };

  imports = [
    ../adef/modules.nix
    ../adef/inputs.nix
   ];

}
