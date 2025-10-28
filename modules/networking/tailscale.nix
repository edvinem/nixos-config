{ lib, config, pkgs, ... }:

with lib;

{
  options.networking.tailscale = {
    enable = mkEnableOption "Enable Tailscale VPN";

    useRoutingFeatures = mkOption {
      type = types.enum [ "none" "client" "server" "both" ];
      default = "none";
      description = ''
        Enables routing features for subnet routers and exit nodes.
        - none: No routing features
        - client: Use exit nodes and subnet routers
        - server: Act as exit node or subnet router
        - both: Both client and server routing features
        
        Note: This automatically enables IP forwarding when needed.
      '';
    };

    enableNAT = mkOption {
      type = types.bool;
      default = true;
      description = ''
        Enable NAT/masquerading for Tailscale traffic.
        Required for subnet routing and exit nodes to work properly.
        Disable if you're handling NAT elsewhere or using a different firewall setup.
      '';
    };

    authKeyFile = mkOption {
      type = types.nullOr types.path;
      default = null;
      example = "/run/secrets/tailscale-auth";
      description = ''
        Path to file containing authentication key.
        Alternative to using sops.
      '';
    };

    useSops = mkOption {
      type = types.bool;
      default = false;
      description = ''
        Use sops-nix for secret management.
        Requires sops secret named 'tailscale_auth_key'.
      '';
    };

    sopsFile = mkOption {
      type = types.nullOr types.path;
      default = null;
      example = literalExpression "../../secrets/hostname/secrets.yaml";
      description = ''
        Path to the sops secrets file containing tailscale_auth_key.
        Only used when useSops = true.
      '';
    };

    interfaceName = mkOption {
      type = types.str;
      default = "tailscale0";
      example = "userspace-networking";
      description = ''
        Name of the Tailscale network interface.
        Set to "userspace-networking" for containers or rootless operation.
      '';
    };

    port = mkOption {
      type = types.int;
      default = 41641;
      description = "UDP port for Tailscale to listen on";
    };

    extraUpFlags = mkOption {
      type = types.listOf types.str;
      default = [];
      example = [ "--accept-routes" "--accept-dns=false" "--advertise-exit-node" ];
      description = ''
        Additional flags to pass to 'tailscale up' command.
        Common options:
        - --accept-routes: Accept subnet routes from other nodes
        - --accept-dns=false: Don't accept DNS configuration from Tailscale
        - --advertise-exit-node: Advertise this node as an exit node
        - --advertise-routes=ROUTES: Advertise subnet routes (e.g., "192.168.1.0/24")
        - --ssh: Enable Tailscale SSH
        - --hostname=NAME: Set custom hostname
      '';
    };

    openFirewall = mkOption {
      type = types.bool;
      default = true;
      description = "Open UDP port in firewall for Tailscale";
    };

    checkReversePathFilter = mkOption {
      type = types.bool;
      default = true;
      description = ''
        Set networking.firewall.checkReversePath to "loose" when using exit nodes.
        Required for exit node functionality to work properly.
      '';
    };
  };

  config = mkIf config.networking.tailscale.enable {
    # Assertions for proper configuration
    assertions = [
      {
        assertion = config.networking.tailscale.useSops -> (config.networking.tailscale.sopsFile != null);
        message = "networking.tailscale.sopsFile must be set when useSops is enabled";
      }
      {
        assertion = !(config.networking.tailscale.useSops && config.networking.tailscale.authKeyFile != null);
        message = "Cannot use both useSops and authKeyFile. Choose one method.";
      }
      {
        assertion = 
          (config.networking.tailscale.useRoutingFeatures == "server" || 
           config.networking.tailscale.useRoutingFeatures == "both") -> 
          config.networking.tailscale.enableNAT || 
          (builtins.trace "Warning: Routing features enabled but NAT is disabled. Subnet routing may not work." true);
        message = "";
      }
    ];

    # Enable Tailscale service
    # useRoutingFeatures automatically handles IP forwarding - no manual sysctl needed!
    services.tailscale = {
      enable = true;
      port = config.networking.tailscale.port;
      interfaceName = config.networking.tailscale.interfaceName;
      useRoutingFeatures = config.networking.tailscale.useRoutingFeatures;
    };

    # Configure sops secret if using sops
    sops.secrets = mkIf config.networking.tailscale.useSops {
      tailscale_auth_key = {
        sopsFile = config.networking.tailscale.sopsFile;
        mode = "0400";
        owner = "root";
        group = "root";
      };
    };

    # Open firewall port if requested
    networking.firewall.allowedUDPPorts = mkIf config.networking.tailscale.openFirewall [
      config.networking.tailscale.port
    ];

    # Fix reverse path filtering for exit nodes
    networking.firewall.checkReversePath = mkIf config.networking.tailscale.checkReversePathFilter "loose";

    # Auto-connect with authentication key
    systemd.services.tailscale-autoconnect = mkIf (
      config.networking.tailscale.useSops || 
      config.networking.tailscale.authKeyFile != null
    ) {
      description = "Automatic connection to Tailscale";
      after = [ "network-pre.target" "tailscale.service" ];
      wants = [ "network-pre.target" "tailscale.service" ];
      wantedBy = [ "multi-user.target" ];

      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
      };

      script = let
        authKeyPath = if config.networking.tailscale.useSops
          then config.sops.secrets.tailscale_auth_key.path
          else config.networking.tailscale.authKeyFile;
        extraFlags = concatStringsSep " " config.networking.tailscale.extraUpFlags;
      in ''
        # Wait for tailscaled to be ready
        sleep 2

        # Check if already authenticated
        status="$(${pkgs.tailscale}/bin/tailscale status -json | ${pkgs.jq}/bin/jq -r .BackendState)"

        if [ "$status" != "Running" ]; then
          ${pkgs.tailscale}/bin/tailscale up \
            --auth-key="$(cat ${authKeyPath})" \
            ${extraFlags}
        fi
      '';
    };

    # Enable nftables for IPv6 NAT support (only if NAT enabled and routing features enabled)
    networking.nftables.enable = mkIf (
      config.networking.tailscale.enableNAT &&
      (config.networking.tailscale.useRoutingFeatures == "server" ||
       config.networking.tailscale.useRoutingFeatures == "both")
    ) true;

    # Add NAT rules for subnet routing (only if enabled)
    environment.etc."nftables-tailscale.nft" = mkIf (
      config.networking.tailscale.enableNAT &&
      (config.networking.tailscale.useRoutingFeatures == "server" ||
       config.networking.tailscale.useRoutingFeatures == "both")
    ) {
      text = ''
        table ip tailscale_nat {
          chain postrouting {
            type nat hook postrouting priority srcnat;
            policy accept;

            # Masquerade Tailscale traffic going to local networks
            iifname "${config.networking.tailscale.interfaceName}" oifname != "${config.networking.tailscale.interfaceName}" masquerade
          }
        }

        table ip6 tailscale_nat {
          chain postrouting {
            type nat hook postrouting priority srcnat;
            policy accept;

            # Masquerade IPv6 Tailscale traffic
            iifname "${config.networking.tailscale.interfaceName}" oifname != "${config.networking.tailscale.interfaceName}" masquerade
          }
        }
      '';
    };

    systemd.services.nftables-tailscale = mkIf (
      config.networking.tailscale.enableNAT &&
      (config.networking.tailscale.useRoutingFeatures == "server" ||
       config.networking.tailscale.useRoutingFeatures == "both")
    ) {
      description = "Tailscale NAT rules for subnet routing";
      after = [ "nftables.service" "tailscale.service" ];
      requires = [ "nftables.service" ];
      before = [ "multi-user.target" ];
      wantedBy = [ "multi-user.target" ];

      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
        ExecStart = "${pkgs.nftables}/bin/nft -f /etc/nftables-tailscale.nft";
        ExecReload = "${pkgs.nftables}/bin/nft -f /etc/nftables-tailscale.nft";
      };
    };

    # Install Tailscale package
    environment.systemPackages = with pkgs; [
      tailscale
    ];
  };
}