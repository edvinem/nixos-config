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
      
      # Host Keys - Server's identity keys (auto-generated)
      hostKeys = [
        {
          type = "ed25519";
          path = "/etc/ssh/ssh_host_ed25519_key";
          rounds = 100;  # Extra KDF rounds for security
        }
        {
          type = "rsa";
          bits = 4096;
          path = "/etc/ssh/ssh_host_rsa_key";
          openSSHFormat = true;  # Modern format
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
        X11Forwarding = false;  # Enable only if you need it
        AllowAgentForwarding = false;  # Security risk if enabled
        AllowTcpForwarding = false;  # Disable port forwarding by default
        GatewayPorts = "no";
        
        # Performance & Reliability
        UseDns = false;  # Faster connections
        Compression = true;
        TCPKeepAlive = true;
        ClientAliveInterval = 300;  # 5 minutes
        ClientAliveCountMax = 2;  # Disconnect after 10 min idle
        
        # Logging
        LogLevel = "VERBOSE";  # Log authentication attempts
        SyslogFacility = "AUTH";
        PrintMotd = false;  # We'll use our own MOTD
        
        # Strict security
        StrictModes = true;
        MaxAuthTries = 3;
        MaxSessions = 10;
        LoginGraceTime = 30;  # 30 seconds to authenticate
        
        # ============================================
        # Modern Cryptography (2024 Best Practices)
        # ============================================
        
        # Key Exchange Algorithms (strongest first)
        KexAlgorithms = [
          "curve25519-sha256"
          "curve25519-sha256@libssh.org"
          "diffie-hellman-group-exchange-sha256"
          "diffie-hellman-group16-sha512"
          "diffie-hellman-group18-sha512"
        ];
        
        # Ciphers (strongest first)
        Ciphers = [
          "chacha20-poly1305@openssh.com"
          "aes256-gcm@openssh.com"
          "aes128-gcm@openssh.com"
          "aes256-ctr"
          "aes192-ctr"
          "aes128-ctr"
        ];
        
        # MACs (Message Authentication Codes)
        Macs = [
          "hmac-sha2-512-etm@openssh.com"
          "hmac-sha2-256-etm@openssh.com"
          "umac-128-etm@openssh.com"
          "hmac-sha2-512"
          "hmac-sha2-256"
          "umac-128@openssh.com"
        ];
        
        # Host Key Algorithms
        HostKeyAlgorithms = [
          "ssh-ed25519"
          "ssh-ed25519-cert-v01@openssh.com"
          "rsa-sha2-512"
          "rsa-sha2-256"
        ];
        
        # Public Key Accepted Types
        PubkeyAcceptedAlgorithms = [
          "ssh-ed25519"
          "ssh-ed25519-cert-v01@openssh.com"
          "rsa-sha2-512"
          "rsa-sha2-256"
        ];
      };
      
      # Extra configuration
      extraConfig = config.networking.ssh.extraConfig;
    };
    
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
    services.fail2ban = mkIf config.networking.ssh.enableFail2ban {
      enable = true;
      maxretry = 3;
      ignoreIP = [
        "127.0.0.1/8"
        "::1/128"
        # Add your trusted IPs here
      ];
      
      jails.sshd = ''
        enabled = true
        port = ${toString config.networking.ssh.port}
        filter = sshd
        logpath = /var/log/auth.log
        maxretry = 3
        findtime = 600
        bantime = 3600
        action = iptables[name=SSH, port=${toString config.networking.ssh.port}, protocol=tcp]
      '';
    };
    
    # ============================================
    # Firewall Configuration
    # ============================================
    # Note: Firewall rules should be configured in your nftables.nix
    # SSH port and rate limiting rules belong there
    
    # ============================================
    # System Packages
    # ============================================
    environment.systemPackages = with pkgs; [
      openssh
      ssh-audit  # SSH server auditing tool
      mosh       # Mobile shell (robust SSH alternative)
    ];
    
    # ============================================
    # Custom MOTD (Message of the Day)
    # ============================================
    users.motd = ''
      
      ╔════════════════════════════════════════════════╗
      ║          Welcome to ${config.networking.hostName}
      ║  SSH Security: HARDENED                        
      ║  Monitoring:   ACTIVE                          
      ╚════════════════════════════════════════════════╝
      
      Last login will be shown below:
    '';
    
    # ============================================
    # Monitoring & Logging
    # ============================================
    
    # Enhanced auth logging
    services.journald.extraConfig = ''
      SystemMaxUse=500M
      MaxRetentionSec=1month
    '';
    
    # Systemd service hardening for sshd
    systemd.services.sshd.serviceConfig = {
      # Security hardening
      ProtectSystem = "strict";
      ProtectHome = true;
      PrivateTmp = true;
      NoNewPrivileges = true;
      
      # Resource limits
      LimitNOFILE = 524288;
      
      # Restart on failure
      Restart = "on-failure";
      RestartSec = "5s";
    };
  };
}