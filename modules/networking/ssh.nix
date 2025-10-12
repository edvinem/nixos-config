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
      
      # Use default host key configuration (auto-generates in /etc/ssh/)
      # NixOS will automatically generate these keys if they don't exist:
      # - /etc/ssh/ssh_host_ed25519_key
      # - /etc/ssh/ssh_host_ed25519_key.pub
      # - /etc/ssh/ssh_host_rsa_key (if needed)
      # - /etc/ssh/ssh_host_rsa_key.pub (if needed)
      
      # We don't specify hostKeys here to use NixOS defaults
      # This ensures keys are in standard locations
      
      # Enable SFTP subsystem
      allowSFTP = true;
      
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
        PubkeyAuthentication = true;
        AuthorizedKeysFile = ".ssh/authorized_keys";  # Default location
        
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
        
        # Use only strong host key algorithms
        HostKeyAlgorithms = "ssh-ed25519,rsa-sha2-512,rsa-sha2-256";
      };
      
      # Extra configuration
      extraConfig = config.networking.ssh.extraConfig;
    };
    
    # ============================================
    # SSH Client Configuration
    # ============================================
    programs.ssh = {
      startAgent = true;
      
      # Client configuration
      extraConfig = ''
        # Use standard locations for keys
        UserKnownHostsFile ~/.ssh/known_hosts
        
        # Connection sharing for faster subsequent connections
        ControlMaster auto
        ControlPath ~/.ssh/control-%r@%h:%p
        ControlPersist 10m
        
        # Security defaults for client
        HashKnownHosts yes
        
        # Preferred algorithms (client side)
        HostKeyAlgorithms ssh-ed25519,rsa-sha2-512,rsa-sha2-256
        KexAlgorithms curve25519-sha256,curve25519-sha256@libssh.org
        Ciphers chacha20-poly1305@openssh.com,aes256-gcm@openssh.com,aes128-gcm@openssh.com
        MACs hmac-sha2-512-etm@openssh.com,hmac-sha2-256-etm@openssh.com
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
  };
}