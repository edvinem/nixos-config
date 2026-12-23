{ config, pkgs, lib, ... }:

let
  avanza-sync = /home/nixuser/avanza-sheets-sync;
  avanza-sync-pkg = (import avanza-sync).packages.${pkgs.system}.default;
in
{
  # Import sops-nix
  imports = [ 
    <sops-nix/modules/sops>
  ];

  # Configure sops for this host
  sops.defaultSopsFile = ./secrets.yaml;
  sops.age.sshKeyPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];
  
  # Define secrets
  sops.secrets."avanza/username" = {
    owner = "avanza-sync";
    group = "avanza-sync";
    mode = "0400";
  };
  
  sops.secrets."avanza/password" = {
    owner = "avanza-sync";
    group = "avanza-sync";
    mode = "0400";
  };
  
  sops.secrets."avanza/totp_secret" = {
    owner = "avanza-sync";
    group = "avanza-sync";
    mode = "0400";
  };
  
  sops.secrets."google/service_account_json" = {
    owner = "avanza-sync";
    group = "avanza-sync";
    mode = "0400";
    path = "/run/secrets/google_service_account.json";
  };
  
  sops.secrets."google/spreadsheet_id" = {
    owner = "avanza-sync";
    group = "avanza-sync";
    mode = "0400";
  };

  # Create system user
  users.users.avanza-sync = {
    isSystemUser = true;
    group = "avanza-sync";
    home = "/var/lib/avanza-sync";
    createHome = true;
  };
  
  users.groups.avanza-sync = {};

  # SystemD service
  systemd.services.avanza-sheets-sync = {
    description = "Avanza to Google Sheets Sync";
    after = [ "network-online.target" ];
    wants = [ "network-online.target" ];
    wantedBy = [ "multi-user.target" ];
    
    # Restart on failure
    serviceConfig = {
      Type = "simple";
      User = "avanza-sync";
      Group = "avanza-sync";
      
      # Working directory
      WorkingDirectory = "/var/lib/avanza-sync";
      
      # Load credentials securely
      LoadCredential = [
        "AVANZA_USERNAME:${config.sops.secrets."avanza/username".path}"
        "AVANZA_PASSWORD:${config.sops.secrets."avanza/password".path}"
        "AVANZA_TOTP_SECRET:${config.sops.secrets."avanza/totp_secret".path}"
        "GOOGLE_SPREADSHEET_ID:${config.sops.secrets."google/spreadsheet_id".path}"
      ];
      
      # Environment variables
      Environment = [
        "NODE_ENV=production"
        "GOOGLE_PRIVATE_KEY_JSON_FILE=/run/secrets/google_service_account.json"
      ];
      
      # Start command
      ExecStart = "${avanza-sync-pkg}/bin/avanza-sheets-sync";
      
      # Security hardening
      NoNewPrivileges = true;
      PrivateTmp = true;
      ProtectSystem = "strict";
      ProtectHome = true;
      ReadWritePaths = [ "/var/lib/avanza-sync" ];
      
      # Devices
      PrivateDevices = true;
      ProtectKernelTunables = true;
      ProtectControlGroups = true;
      RestrictAddressFamilies = [ "AF_INET" "AF_INET6" ];
      LockPersonality = true;
      MemoryDenyWriteExecute = true;
      RestrictRealtime = true;
      RestrictSUIDSGID = true;
      SystemCallFilter = "@system-service";
      SystemCallErrorNumber = "EPERM";
      
      # Restart policy
      Restart = "always";
      RestartSec = "30s";
      StartLimitInterval = "10min";
      StartLimitBurst = 3;
    };
    
    # Run after secrets are decrypted
    after = [ "sops-nix.service" ];
    requires = [ "sops-nix.service" ];
  };

  # Optional: Backup service for Google Sheets data
  systemd.services.avanza-backup = {
    description = "Backup Avanza sync data";
    serviceConfig = {
      Type = "oneshot";
      User = "avanza-sync";
      ExecStart = pkgs.writeShellScript "backup-avanza" ''
        ${pkgs.rclone}/bin/rclone copy \
          /var/lib/avanza-sync \
          backup:/avanza-sync/$(${pkgs.coreutils}/bin/date +%Y%m%d) \
          --config /var/lib/avanza-sync/.rclone.conf
      '';
    };
  };

  systemd.timers.avanza-backup = {
    description = "Daily backup of Avanza sync data";
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnCalendar = "daily";
      Persistent = true;
    };
  };
}