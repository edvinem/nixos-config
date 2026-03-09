{ config, lib, pkgs, ... }:

let
  cfg = config.networking.wifi-ap;
in
{
  options.networking.wifi-ap = {
    enable = lib.mkEnableOption "WiFi access point with NAT forwarding";

    interface = lib.mkOption {
      type = lib.types.str;
      default = "wlan0";
      description = "Wireless interface to use as AP.";
    };

    upstreamInterface = lib.mkOption {
      type = lib.types.str;
      default = "eth0";
      description = "Upstream interface (e.g. ethernet with fiber).";
    };

    ssid = lib.mkOption {
      type = lib.types.str;
      default = "NixAP";
      description = "SSID for the access point.";
    };

    password = lib.mkOption {
      type = lib.types.str;
      description = "WPA3-SAE password for the access point.";
    };

    channel = lib.mkOption {
      type = lib.types.int;
      default = 36;
      description = "WiFi channel. Use 1-11 for 2.4GHz, 36+ for 5GHz.";
    };

    subnet = lib.mkOption {
      type = lib.types.str;
      default = "192.168.4";
      description = "First three octets of the AP subnet (e.g. 192.168.4).";
    };

    gatewayAddress = lib.mkOption {
      type = lib.types.str;
      default = "${cfg.subnet}.1";
      defaultText = lib.literalExpression ''"''${cfg.subnet}.1"'';
      description = "Gateway IP for the AP interface.";
    };

    dhcpRange = {
      start = lib.mkOption {
        type = lib.types.str;
        default = "${cfg.subnet}.50";
        defaultText = lib.literalExpression ''"''${cfg.subnet}.50"'';
        description = "Start of DHCP range.";
      };
      end = lib.mkOption {
        type = lib.types.str;
        default = "${cfg.subnet}.150";
        defaultText = lib.literalExpression ''"''${cfg.subnet}.150"'';
        description = "End of DHCP range.";
      };
      leaseTime = lib.mkOption {
        type = lib.types.str;
        default = "24h";
        description = "DHCP lease duration.";
      };
    };

    band = lib.mkOption {
      type = lib.types.enum [ "2g" "5g" ];
      default = if cfg.channel >= 36 then "5g" else "2g";
      defaultText = lib.literalExpression ''if channel >= 36 then "5g" else "2g"'';
      description = "Frequency band. Inferred from channel by default.";
    };

    wpa3Transition = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Allow both WPA2 and WPA3 clients (transition mode). If false, strict WPA3-SAE only.";
    };

    dnsServers = lib.mkOption {
      type = lib.types.str;
      default = "1.1.1.1, 9.9.9.9";
      description = "Comma-separated DNS servers handed to AP clients via DHCP.";
    };

    countryCode = lib.mkOption {
      type = lib.types.str;
      default = "SE";
      description = "Regulatory domain country code.";
    };
  };

  config = lib.mkIf cfg.enable {

    # IP forwarding
    boot.kernel.sysctl."net.ipv4.ip_forward" = 1;

    # Static IP on AP interface
    networking.interfaces.${cfg.interface}.ipv4.addresses = [{
      address = cfg.gatewayAddress;
      prefixLength = 24;
    }];

    # Exclude AP interface from NetworkManager
    networking.networkmanager.unmanaged = [ cfg.interface ];

    # NAT: AP clients → upstream
    networking.nat = {
      enable = true;
      internalInterfaces = [ cfg.interface ];
      externalInterface = cfg.upstreamInterface;
    };

    # Allow DHCP on AP interface
    networking.firewall.interfaces.${cfg.interface}.allowedUDPPorts = [ 67 ];

    # hostapd
    services.hostapd = {
      enable = true;
      radios.${cfg.interface} = {
        countryCode = cfg.countryCode;
        wifi4.enable = true;
        wifi5.enable = (cfg.band == "5g");
        channel = cfg.channel;
        networks.${cfg.interface} = {
          ssid = cfg.ssid;
          authentication = {
            mode = if cfg.wpa3Transition then "wpa3-sae-transition" else "wpa3-sae";
            saePasswords = [{ password = cfg.password; }];
          };
        };
      };
    };

    # Kea DHCP4 for AP clients
    services.kea.dhcp4 = {
      enable = true;
      settings = {
        interfaces-config.interfaces = [ cfg.interface ];
        lease-database = {
          name = "/var/lib/kea/dhcp4.leases";
          persist = true;
          type = "memfile";
        };
        renew-timer = 1000;
        rebind-timer = 2000;
        valid-lifetime = 86400;
        subnet4 = [{
          id = 1;
          subnet = "${cfg.subnet}.0/24";
          pools = [{ pool = "${cfg.dhcpRange.start} - ${cfg.dhcpRange.end}"; }];
          option-data = [
            { name = "routers";             data = cfg.gatewayAddress; }
            { name = "domain-name-servers"; data = cfg.dnsServers; }
          ];
        }];
      };
    };
  };
}
