{ config, pkgs, ... }: 

{
  ### JADE ###
  # Old laptop, no EFI.
  # Hyprland, No nvidia.

  ### SYSTEM ###
  networking.hostName = "jade";
  system.stateVersion = "25.11";
  system.nixos.tags = [ "jade-init" ];

  ### USER ###
  users.users.elliot = {
    isNormalUser = true;
    home = "/home/elliot";
    description = "";
    shell = pkgs.zsh;
    group = "elliot";
    extraGroups = [ "wheel" "networkmanager" ];
  };
  users.groups.elliot = {};
  
  ### MISC ###
  programs.zsh.enable = true;

  ### MODULES ###
  system.core.enable = true;
  system.core.cpuGovernor = "ondemand";
  system.kernel.flavor = "latest";
  system.bootloader = {
    enable = true;
    type = "bios";
    loader = "grub";
    device = "/dev/sda";
    secureBoot = true;
    timeout = 3;
    enableEditor = true;
  };
  system.keyboard.enable = true;
  system.sound.enable = true;
  system.autoLogin.enable = false;

  desktop.hyprland.enable = true;

  networking.mullvad.enable = true;
  networking.tailscale.enable = true;
  networking.ssh.enable = false;
  
  packages.packages.enable = true;
  packages.sec-tools.enable = false;
  packages.hax-tools.enable = false;
  packages.vm-tools.enable = false;
  packages.server-tools.enable = true;

  security.fail2ban.enable = false;
  security.apparmor.enable = true;
  security.firewall = {
    enable = true;

    # INPUT
    allowedInputTCPPorts = [];
    allowedInputUDPPorts = [];
    
    # FORWARD
    enableForwarding = false;
    allowedForwardTCPPorts = [];
    allowedForwardUDPPorts = [];
    
    # OUTPUT
    strictOutput = true; 
    allowedOutputTCPPorts = [ 22 53 80 443 ];
    allowedOutputUDPPorts = [ 53 ]; 

    logLevel = "dropped"; # Options: "none" | "dropped" | "all"
  };
  
   imports = [
    ../adef/inputs.nix
    ../adef/modules.nix
  ];
}
