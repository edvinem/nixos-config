{ lib, config, pkgs, ... }:

with lib;

{
  options.security.firewall.enable = mkEnableOption "Enable nftables-based firewall with default policy drop.";

  config = mkIf config.security.firewall.enable {
    networking.nftables.enable = true;
    networking.firewall.enable = false; # Disable legacy iptables

    # networking.interfaces.wg0-mullvad = {}; # Define interface so systemd doesn't fail

    systemd.services.nftables = {
      wantedBy = [ "multi-user.target" ];
      serviceConfig = {
        Type = "oneshot";
        ExecStart = "${pkgs.nftables}/bin/nft -f /etc/nftables.nft";
        RemainAfterExit = true;
      };
    };

    environment.etc."nftables.nft".text = ''
      flush ruleset

      table inet filter {
        chain input {
          type filter hook input priority 0;
          policy drop;

          iif "lo" accept
          ct state established,related accept
          ip protocol icmp accept

          # SSH
          tcp dport 22 accept

          # Deluge
          tcp dport 58846 accept
          tcp dport 8112 accept
          tcp dport 6881-6889 accept
          udp dport 6881-6889 accept

          counter log prefix "nftables-input-drop: " flags all
          drop
        }

        chain forward {
          type filter hook forward priority 0;
          policy drop;
          counter log prefix "nftables-forward-drop: " flags all
          drop
        }

        chain output {
          type filter hook output priority 0;
          policy drop;

          oif "lo" accept
          ct state established,related accept
          ip protocol icmp accept
          udp dport 53 accept
          tcp dport 53 accept
          tcp dport { 80, 443 } accept
          udp dport 123 accept
          tcp dport 22 accept

          counter log prefix "nftables-output-drop: " flags all
          drop
        }
      }
    '';
  };
}
