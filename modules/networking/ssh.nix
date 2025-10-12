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
      
      # Host Keys - Server's identity keys (using default paths)
      # These are generated ONCE and persist across rebuilds
      hostKeys = 
        if config.networking.ssh.hostKeyType == "ed25519" then [
          {
            type = "ed25519";
            path = "/etc/ssh/ssh_host_ed25519_key";
            # No rounds specified = uses OpenSSH defaults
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
        PubkeyAuthentication = true;
        
        # Use default authorized_keys location
        AuthorizedKeysFile = ".ssh/authorized_keys";
        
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
        PrintMotd = false;  # Handled by login-message module if enabled
        
        # Strict security
        StrictModes = true;
        MaxAuthTries = 3;
        MaxSessions = 10;
        LoginGraceTime = 30;  # 30 seconds to authenticate
        
        # Host key algorithms based on what's enabled
        HostKeyAlgorithms = 
          if config.networking.ssh.hostKeyType == "ed25519" then
            "ssh-ed25519"
          else if config.networking.ssh.hostKeyType == "rsa" then
            "rsa-sha2-512,rsa-sha2-256"
          else
            "ssh-ed25519,rsa-sha2-512,rsa-sha2-256";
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
        # Use default locations
        UserKnownHostsFile ~/.ssh/known_hosts
        IdentityFile ~/.ssh/id_ed25519
        IdentityFile ~/.ssh/id_rsa
        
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
      ssh-audit  # SSH server auditing tool
      mosh       # Mobile shell (robust SSH alternative)
    ];
    
    # ============================================
    # Monitoring & Logging
    # ============================================
    
    # Enhanced auth logging
    services.journald.extraConfig = ''
      SystemMaxUse=500M
      MaxRetentionSec=1month
    '';
    
    # ============================================
    # Activation Script for Permissions
    # ============================================
    # Ensure SSH directories have proper permissions for all users
    system.activationScripts.sshDirectoryPermissions = ''
      # Fix permissions for all user SSH directories
      for userHome in /home/*; do
        if [ -d "$userHome" ]; then
          username=$(basename "$userHome")
          if id "$username" &>/dev/null; then
            # Create .ssh directory if it doesn't exist
            if [ ! -d "$userHome/.ssh" ]; then
              mkdir -p "$userHome/.ssh"
            fi
            
            # Set proper ownership and permissions
            chown -R "$username:users" "$userHome/.ssh"
            chmod 700 "$userHome/.ssh"
            
            # Fix authorized_keys if it exists
            if [ -f "$userHome/.ssh/authorized_keys" ]; then
              chmod 600 "$userHome/.ssh/authorized_keys"
            fi
            
            # Fix private keys if they exist
            for keyfile in "$userHome/.ssh/id_"*; do
              if [ -f "$keyfile" ] && [ ! "$keyfile" = *.pub ]; then
                chmod 600 "$keyfile"
              fi
            done
            
            # Fix public keys
            for pubfile in "$userHome/.ssh/"*.pub; do
              if [ -f "$pubfile" ]; then
                chmod 644 "$pubfile"
              fi
            done
          fi
        fi
      done
    '';
  };
}