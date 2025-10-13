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
    
    # New key management options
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
    
    authorizedKeysPath = mkOption {
      type = types.str;
      default = "/etc/ssh/authorized_keys.d/%u";
      example = ".ssh/authorized_keys";
      description = "Path for authorized_keys file (relative to user home or absolute)";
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
      
      # Automatically open firewall port
      openFirewall = true;
      
      # Listen on specified port
      ports = [ config.networking.ssh.port ];
      
      # Configure authorized keys path
      authorizedKeysFiles = [ config.networking.ssh.authorizedKeysPath ];
      
      # Host Keys - Server's identity keys (generated ONCE, never regenerated)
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
        else [ # both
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
      
      # Enable SFTP subsystem
      allowSFTP = true;
      sftpServerExecutable = "internal-sftp";
      sftpFlags = [ "-f AUTHPRIV" "-l INFO" ];
      
      # Banner (optional - shows before login)
      banner = ''
        ╔═══════════════════════════════════════════╗
        ║   Authorized access only!                 ║
        ║   All activity is monitored and logged.   ║
        ╚═══════════════════════════════════════════╝
      '';
      
      # ============================================
      # Security Settings
      # ============================================
      settings = {
        # Authentication
        PermitRootLogin = "no";
        PasswordAuthentication = false;
        KbdInteractiveAuthentication = false;
        ChallengeResponseAuthentication = false;
        PubkeyAuthentication = true;
        
        # PAM (keep enabled for session management)
        UsePAM = true;
        
        # Disable empty passwords
        PermitEmptyPasswords = false;
        
        # User restrictions
        AllowUsers = if config.networking.ssh.allowedUsers != [] 
                     then config.networking.ssh.allowedUsers 
                     else null;
        
        # Disable dangerous features
        PermitUserEnvironment = false;
        X11Forwarding = false;
        AllowAgentForwarding = false;
        AllowTcpForwarding = false;
        GatewayPorts = "no";
        
        # Performance & Reliability
        UseDns = false;
        Compression = true;
        TCPKeepAlive = true;
        ClientAliveInterval = 300;
        ClientAliveCountMax = 2;
        
        # Logging
        LogLevel = "VERBOSE";
        SyslogFacility = "AUTH";
        PrintMotd = false;
        
        # Strict security
        StrictModes = true;
        MaxAuthTries = 3;
        MaxSessions = 10;
        LoginGraceTime = 30;
      };
      
      # Extra configuration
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
      
      # Extra client configuration
      extraConfig = ''
        # Connection sharing for faster subsequent connections
        ControlMaster auto
        ControlPath ~/.ssh/control-%r@%h:%p
        ControlPersist 10m
        
        # Security defaults for client
        HashKnownHosts yes
        
        # Preferred algorithms (client side)
        HostKeyAlgorithms ssh-ed25519,rsa-sha2-512,rsa-sha2-256
        KexAlgorithms curve25519-sha256,curve25519-sha256@libssh.org,diffie-hellman-group-exchange-sha256
        Ciphers chacha20-poly1305@openssh.com,aes256-gcm@openssh.com,aes128-gcm@openssh.com
        MACs hmac-sha2-512-etm@openssh.com,hmac-sha2-256-etm@openssh.com
        
        # Visual host key for verification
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