{ lib, config, pkgs, ... }:

with lib;

{
  options.networking.ssh = {
    enable = mkEnableOption "Enable and configure OpenSSH server with secure defaults";
    
    port = mkOption {
      type = types.int;
      default = 22;
      description = "SSH port to listen on";
    };
    
    hostKeyType = mkOption {
      type = types.enum [ "ed25519" "rsa" "both" ];
      default = "ed25519";
      description = "Type of SSH host key to generate (ed25519, rsa, or both)";
    };
    
    enableFail2ban = mkOption {
      type = types.bool;
      default = true;
      description = "Enable fail2ban protection for SSH";
    };
    
    allowedUsers = mkOption {
      type = types.listOf types.str;
      default = [];
      example = [ "user1" "user2" ];
      description = "List of users allowed to SSH (empty = all users allowed)";
    };
    
    userKeys = mkOption {
      type = types.attrsOf (types.listOf types.str);
      default = {};
      example = {
        nixuser = [
          "ssh-ed25519 AAAA... user@host"
        ];
      };
      description = "SSH public keys per user";
    };

    allowTcpForwarding = mkOption {
      type = types.bool;
      default = true;  # VS Code needs this
      description = "Allow TCP forwarding (required for VS Code Remote SSH)";
    };
    
    extraConfig = mkOption {
      type = types.lines;
      default = "";
      description = "Extra SSH daemon configuration";
    };
  };

  config = mkIf config.networking.ssh.enable {
    
    # ============================================
    # OpenSSH Server Configuration
    # ============================================
    services.openssh = {
      enable = true;
      openFirewall = true;
      ports = [ config.networking.ssh.port ];
      
      hostKeys = 
        if config.networking.ssh.hostKeyType == "ed25519" then [
          {
            type = "ed25519";
            path = "/etc/ssh/ssh_host_ed25519_key";
          }
        ]
        else if config.networking.ssh.hostKeyType == "rsa" then [
          {
            type = "rsa";
            bits = 4096;
            path = "/etc/ssh/ssh_host_rsa_key";
          }
        ]
        else [
          {
            type = "ed25519";
            path = "/etc/ssh/ssh_host_ed25519_key";
          }
          {
            type = "rsa";
            bits = 4096;
            path = "/etc/ssh/ssh_host_rsa_key";
          }
        ];
      
      allowSFTP = true;
      sftpServerExecutable = "internal-sftp";
      sftpFlags = [ "-f AUTHPRIV" "-l INFO" ];
      
      banner = ''
        ╔═══════════════════════════════════════════╗
        ║   Authorized access only!                 ║
        ║   All activity is monitored and logged.   ║
        ╚═══════════════════════════════════════════╝
      '';
      
      settings = {
        PermitRootLogin = "no";
        PasswordAuthentication = false;
        KbdInteractiveAuthentication = false;
        ChallengeResponseAuthentication = false;
        PubkeyAuthentication = true;
        UsePAM = true;
        PermitEmptyPasswords = false;
        
        AllowUsers = if config.networking.ssh.allowedUsers != [] 
                     then config.networking.ssh.allowedUsers 
                     else null;
        
        PermitUserEnvironment = false;
        X11Forwarding = false;
        AllowAgentForwarding = false;
        AllowTcpForwarding = config.networking.ssh.allowTcpForwarding;
        GatewayPorts = "no";
        
        UseDns = false;
        Compression = true;
        TCPKeepAlive = true;
        ClientAliveInterval = 300;
        ClientAliveCountMax = 2;
        
        LogLevel = "VERBOSE";
        SyslogFacility = "AUTH";
        PrintMotd = false;
        
        StrictModes = true;
        MaxAuthTries = 3;
        MaxSessions = 10;
        LoginGraceTime = 30;
      };
      
      extraConfig = config.networking.ssh.extraConfig;
    };
    
    # ============================================
    # User Key Management
    # ============================================
    users.users = mapAttrs (username: keys: {
      openssh.authorizedKeys.keys = keys;
    }) config.networking.ssh.userKeys;
    
    # ============================================
    # SSH Agent (for client-side key management)
    # ============================================
    programs.ssh = {
      startAgent = true;
      
      extraConfig = ''
        ControlMaster auto
        ControlPath ~/.ssh/control-%r@%h:%p
        ControlPersist 10m
        
        HashKnownHosts yes
        
        HostKeyAlgorithms ssh-ed25519,rsa-sha2-512,rsa-sha2-256
        KexAlgorithms curve25519-sha256,curve25519-sha256@libssh.org,diffie-hellman-group-exchange-sha256
        Ciphers chacha20-poly1305@openssh.com,aes256-gcm@openssh.com,aes128-gcm@openssh.com
        MACs hmac-sha2-512-etm@openssh.com,hmac-sha2-256-etm@openssh.com
        
        VisualHostKey yes
      '';
    };
    
    # ============================================
    # Fail2ban Protection
    # ============================================
    services.fail2ban.enable = mkIf config.networking.ssh.enableFail2ban true;
    
    # ============================================
    # System Packages
    # ============================================
    environment.systemPackages = with pkgs; [
      openssh
      ssh-audit
      mosh
    ];
    
    # ============================================
    # Monitoring & Logging
    # ============================================
    services.journald.extraConfig = ''
      SystemMaxUse=500M
      MaxRetentionSec=1month
    '';
  };
}