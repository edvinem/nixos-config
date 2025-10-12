{ lib, config, pkgs, ... }:

with lib;

{
  options.security.fail2ban-custom = {
    enable = mkEnableOption "Enable fail2ban with custom configuration";
    
    sshPort = mkOption {
      type = types.int;
      default = 22;
      description = "SSH port to protect";
    };
    
    maxRetry = mkOption {
      type = types.int;
      default = 3;
      description = "Number of failed attempts before ban";
    };
    
    banTime = mkOption {
      type = types.int;
      default = 3600;
      description = "Ban duration in seconds (default 1 hour)";
    };
    
    findTime = mkOption {
      type = types.int;
      default = 600;
      description = "Time window for counting retries (default 10 minutes)";
    };
    
    whitelistIPs = mkOption {
      type = types.listOf types.str;
      default = [ "127.0.0.1/8" "::1/128" ];
      description = "IPs that should never be banned";
    };
  };

  config = mkIf config.security.fail2ban-custom.enable {
    
    services.fail2ban = {
      enable = true;
      maxretry = config.security.fail2ban-custom.maxRetry;
      ignoreIP = config.security.fail2ban-custom.whitelistIPs;
      
      # Ban action configuration
      banaction = "nftables-multiport";
      banaction-allports = "nftables-allports";
      
      # Jail configuration for SSH
      jails = {
        sshd = {
          settings = {
            enabled = true;
            port = config.security.fail2ban-custom.sshPort;
            filter = "sshd";
            logpath = "/var/log/auth.log";
            maxretry = config.security.fail2ban-custom.maxRetry;
            findtime = config.security.fail2ban-custom.findTime;
            bantime = config.security.fail2ban-custom.banTime;
            
            # Action with nftables
            action = "%(action_mwl)s";
          };
        };
      };
    };
    
    # Ensure fail2ban starts after networking
    systemd.services.fail2ban = {
      after = [ "network-online.target" ];
      wants = [ "network-online.target" ];
      
      # Restart on failure
      serviceConfig = {
        Restart = "on-failure";
        RestartSec = "5s";
      };
    };
    
    # Install fail2ban package
    environment.systemPackages = with pkgs; [
      fail2ban
    ];
  };
}