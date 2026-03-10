{ lib, config, pkgs, ... }:

with lib;

{
  options.security.firewall = {
    enable = mkEnableOption "Enable nftables-based firewall";

    strictOutput = mkOption {
      type = types.bool;
      default = false;
      description = "Enable strict OUTPUT filtering (not recommended for most setups)";
    };

    sshPort = mkOption {
      type = types.int;
      default = 22;
      description = "SSH port to protect";
    };

    sshRateLimit = mkOption {
      type = types.bool;
      default = true;
      description = "Enable SSH connection rate limiting";
    };

    trustedInterfaces = mkOption {
      type = types.listOf types.str;
      default = [];
      example = [ "tailscale0" "lo" ];
      description = "Network interfaces that have full INPUT access";
    };

    trustedIPs = mkOption {
      type = types.listOf types.str;
      default = [];
      example = [ "192.168.1.0/24" "10.0.0.0/8" ];
      description = "IPs/networks that bypass rate limiting and have full access";
    };

    # INPUT ports
    allowedInputTCPPorts = mkOption {
      type = types.listOf types.int;
      default = [];
      example = [ 80 443 8080 ];
      description = "TCP ports to allow in INPUT chain (services running on this server)";
    };

    allowedInputUDPPorts = mkOption {
      type = types.listOf types.int;
      default = [];
      example = [ 51820 ];
      description = "UDP ports to allow in INPUT chain (services running on this server)";
    };

    # FORWARD
    enableForwarding = mkOption {
      type = types.bool;
      default = false;
      description = ''
        Enable packet forwarding (for router/gateway functionality).
        Note: If using Tailscale with routing features, it will handle IP forwarding automatically.
      '';
    };

    forwardPolicy = mkOption {
      type = types.enum [ "drop" "accept" ];
      default = "drop";
      description = ''
        Default FORWARD chain policy.
        Use "accept" to allow all forwarded traffic (e.g. for a simple NAT AP).
        Use "drop" to only allow explicitly permitted ports and tailscale.
      '';
    };

    allowedForwardTCPPorts = mkOption {
      type = types.listOf types.int;
      default = [];
      example = [ 80 443 ];
      description = "TCP ports to allow in FORWARD chain (when acting as router)";
    };

    allowedForwardUDPPorts = mkOption {
      type = types.listOf types.int;
      default = [];
      example = [ 53 ];
      description = "UDP ports to allow in FORWARD chain (when acting as router)";
    };

    # OUTPUT ports (only used if strictOutput = true)
    allowedOutputTCPPorts = mkOption {
      type = types.listOf types.int;
      default = [ 22 53 80 443 ];
      example = [ 22 25 80 443 587 ];
      description = "TCP ports to allow in OUTPUT chain (only applies when strictOutput = true)";
    };

    allowedOutputUDPPorts = mkOption {
      type = types.listOf types.int;
      default = [ 53 123 ];
      example = [ 53 123 ];
      description = "UDP ports to allow in OUTPUT chain (only applies when strictOutput = true)";
    };

    logLevel = mkOption {
      type = types.enum [ "none" "dropped" "all" ];
      default = "dropped";
      description = "Firewall logging level";
    };
  };

  config = mkIf config.security.firewall.enable {
    networking.nftables.enable = true;
    networking.firewall.enable = false;

    # REMOVED: IP forwarding sysctl settings
    # Let other modules (like Tailscale) handle IP forwarding to avoid conflicts.
    # If you need IP forwarding and aren't using Tailscale routing features,
    # you can manually add this in your host configuration:
    #   boot.kernel.sysctl."net.ipv4.ip_forward" = lib.mkForce 1;

    systemd.services.nftables = {
      wantedBy = [ "multi-user.target" ];
      before = [ "network-pre.target" ];
      wants = [ "network-pre.target" ];
      serviceConfig = {
        Type = "oneshot";
        ExecStart = "${pkgs.nftables}/bin/nft -f /etc/nftables.nft";
        ExecReload = "${pkgs.bash}/bin/bash -c '${pkgs.nftables}/bin/nft delete table inet filter 2>/dev/null || true; ${pkgs.nftables}/bin/nft -f /etc/nftables.nft'";
        ExecStop = "${pkgs.nftables}/bin/nft delete table inet filter 2>/dev/null || true";
        RemainAfterExit = true;
      };
    };

    environment.etc."nftables.nft".text = ''


      table inet filter {
        # ============================================
        # Sets for dynamic management
        # ============================================
        ${optionalString (config.security.firewall.trustedIPs != []) ''
        set trusted_ips {
          type ipv4_addr
          flags interval
          elements = { ${concatStringsSep ", " config.security.firewall.trustedIPs} }
        }
        ''}

        # ============================================
        # INPUT Chain - Traffic destined for this server
        # ============================================
        chain input {
          type filter hook input priority filter;
          policy drop;

          iif "lo" accept
          ct state invalid drop
          ct state established,related accept

          # Trusted interfaces - full access
          ${optionalString (config.security.firewall.trustedInterfaces != [])
            "iifname { ${concatStringsSep ", " (map (i: ''"${i}"'') config.security.firewall.trustedInterfaces)} } accept"}

          # Trusted IPs - full access
          ${optionalString (config.security.firewall.trustedIPs != [])
            "ip saddr @trusted_ips accept"}

          ip protocol icmp icmp type { echo-request, echo-reply, destination-unreachable, time-exceeded } limit rate 5/second accept

          # SSH with optional rate limiting
          ${if config.security.firewall.sshRateLimit then ''
            tcp dport ${toString config.security.firewall.sshPort} ct state new limit rate 5/minute burst 10 packets accept
          '' else ''
            tcp dport ${toString config.security.firewall.sshPort} ct state new accept
          ''}

          # Additional INPUT TCP ports
          ${optionalString (config.security.firewall.allowedInputTCPPorts != [])
            "tcp dport { ${concatMapStringsSep ", " toString config.security.firewall.allowedInputTCPPorts} } ct state new accept"}

          # Additional INPUT UDP ports
          ${optionalString (config.security.firewall.allowedInputUDPPorts != [])
            "udp dport { ${concatMapStringsSep ", " toString config.security.firewall.allowedInputUDPPorts} } accept"}

          # Logging
          ${if config.security.firewall.logLevel == "all" then ''
            counter log prefix "INPUT-DROP: " flags all
          '' else if config.security.firewall.logLevel == "dropped" then ''
            limit rate 3/minute burst 10 packets log prefix "INPUT-DROP: "
          '' else ""}

          drop
        }

        # ============================================
        # FORWARD Chain - Traffic passing through this server
        # ============================================
        chain forward {
          type filter hook forward priority filter;
          ${if config.security.firewall.enableForwarding then ''
            policy ${config.security.firewall.forwardPolicy};

            ct state invalid drop
            ct state established,related accept

            iifname "tailscale0" accept
            oifname "tailscale0" accept

            # FORWARD TCP ports
            ${optionalString (config.security.firewall.allowedForwardTCPPorts != [])
              "tcp dport { ${concatMapStringsSep ", " toString config.security.firewall.allowedForwardTCPPorts} } accept"}

            # FORWARD UDP ports
            ${optionalString (config.security.firewall.allowedForwardUDPPorts != [])
              "udp dport { ${concatMapStringsSep ", " toString config.security.firewall.allowedForwardUDPPorts} } accept"}

            ${if config.security.firewall.forwardPolicy == "drop" then
              if config.security.firewall.logLevel == "all" then ''
                counter log prefix "FORWARD-DROP: "
              '' else if config.security.firewall.logLevel == "dropped" then ''
                limit rate 3/minute burst 10 packets log prefix "FORWARD-DROP: "
              '' else ""
            else ""}

            ${optionalString (config.security.firewall.forwardPolicy == "drop") "drop"}
          '' else ''
            policy drop;
            drop
          ''}
        }

        # ============================================
        # OUTPUT Chain - Traffic originating from this server
        # ============================================
        chain output {
          type filter hook output priority filter;
          ${if config.security.firewall.strictOutput then ''
            policy drop;

            oif "lo" accept
            ct state invalid drop
            ct state established,related accept

            ip protocol icmp accept

            # OUTPUT TCP ports
            ${optionalString (config.security.firewall.allowedOutputTCPPorts != [])
              "tcp dport { ${concatMapStringsSep ", " toString config.security.firewall.allowedOutputTCPPorts} } accept"}

            # OUTPUT UDP ports
            ${optionalString (config.security.firewall.allowedOutputUDPPorts != [])
              "udp dport { ${concatMapStringsSep ", " toString config.security.firewall.allowedOutputUDPPorts} } accept"}

            ${if config.security.firewall.logLevel == "all" then ''
              counter log prefix "OUTPUT-DROP: " flags all
            '' else if config.security.firewall.logLevel == "dropped" then ''
              limit rate 3/minute burst 10 packets log prefix "OUTPUT-DROP: "
            '' else ""}

            drop
          '' else ''
            policy accept;
          ''}
        }
      }
    '';

    environment.systemPackages = with pkgs; [
      nftables
    ];
  };
}