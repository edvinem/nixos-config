{ config, pkgs, ... }: 

{
  ### SYSTEM ###
  networking.hostName = "cobalt";
  system.stateVersion = "25.11";
  system.nixos.tags = [ "cobalt-init" ];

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
  environment.systemPackages = with pkgs; [
    #teams
    blueman
  ];
  #nixpkgs.config.allowUnsupportedSystem = true;
  hardware.bluetooth.enable = true;

  ### MODULES ###
  system.core.enable = true;
  system.core.cpuGovernor = "schedutil";
  system.kernel.flavor = "zen";
  system.bootloader = {
    enable = true;
    type = "efi";
    loader = "systemd-boot";
    secureBoot = false; # FIX THIS BS
    timeout = 2;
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
  packages.server-tools.enable = false;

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
    strictOutput = false; 
    #allowedOutputTCPPorts = [ 22 53 80 443 ];
    #allowedOutputUDPPorts = [ 53 ]; 

    logLevel = "dropped"; # Options: "none" | "dropped" | "all"
  };
  
  
   imports = [
    ../adef/inputs.nix
    ../adef/modules.nix
  ];
}
