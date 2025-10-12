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
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAGwZZ8pBHegRbfZRwlB9RexsDl8sUUDz/vHCCDdnKrs eddsa-key-20251012"
    ];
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
  
  networking.mullvad.enable = true;
  networking.deluge.enable = false;
  networking.ssh = {
    enable = true;
    port = 22; 
    enableFail2ban = true; 
    allowedUsers = [ "nixuser" ];
    
    extraConfig = ''
      # MaxStartups 10:30:60
      ClientAliveCountMax 1
      
      # Example: Allow agent forwarding for specific user
      # Match User nixuser
      #   AllowAgentForwarding yes
      #   AllowTcpForwarding yes
    '';
  };

  security.fail2ban-custom = {
    enable = true;
    sshPort = 22;  # Must match SSH port above
    maxRetry = 3;
    banTime = 3600;  # 1 hour
    findTime = 600;  # 10 minutes
    whitelistIPs = [
      "127.0.0.1/8"
      "::1/128"
      # Add your trusted IPs here, e.g.:
      # "192.168.1.0/24"
    ];
  };


  security.firewall.enable = true;
  security.apparmor.enable = true;

  packages.sec-tools.enable = true;
  packages.hax-tools.enable = true;
  packages.packages.enable = true;

  imports = [
    ../adef/modules.nix
    ../adef/inputs.nix
   ];

}
