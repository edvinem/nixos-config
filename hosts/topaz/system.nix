{ config, pkgs, inputs, ... }: 

{
  ### TOPAZ ###
  # Server host. with EFI.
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
  system.core.cpuGovernor = "performance";
  system.kernel.flavor = "latest";
  system.bootloader = {
    enable = true;
    type = "bios"; # "efi" or "bios" or "none"
    device = "/dev/sda"; # Required for "bios" type
    loader = "grub"; # "systemd-boot" or "grub" (bios only)
    secureBoot = true;
    timeout = 0;  # Autoboot when secure
    enableEditor = false;
  };
  system.proxmox.enable = true;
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

  networking.mullvad.enable = true;
  networking.deluge.enable = false;
  networking.ssh = {
    enable = true;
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
    sshPort = 22;
    sshRateLimit = true;
    trustedIPs = [];
    logLevel = "dropped";
  };
  security.apparmor.enable = true;

  packages.packages.enable = true;
  packages.sec-tools.enable = true;
  packages.hax-tools.enable = true;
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
