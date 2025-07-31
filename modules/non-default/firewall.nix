{ config, lib, pkgs, ... }:

{
  networking.nftables.enable = true;
  networking.firewall.enable = false; # disable legacy iptables

  networking.interfaces.wg0-mullvad = { }; # mullvad interface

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

        # Loopback och established
        iif "lo" accept
        ct state established,related accept

        # Ping
        ip protocol icmp accept

        # SSH (valfritt)
        # tcp dport 22 accept

        # === Deluge support ===

        # Deluge daemon (för GUI-klient)
        tcp dport 58846 accept

        # Web UI
        tcp dport 8112 accept

        # Torrent inkommande anslutningar (default-range v1)
        tcp dport 6881-6889 accept
        udp dport 6881-6889 accept

        # Alternativt: Öppna hela high-ports för inkommande (om du använder dynamic random)
        # tcp dport 49152-65534 accept
        # udp dport 49152-65534 accept

        # Tillåt VPN
        #iifname "wg0-mullvad" accept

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

        # Loopback och established
        oif "lo" accept
        ct state established,related accept

        # ICMP (ping)
        # Tillåt även trafik till Internet (utgående torrents etc.)
        oifname "eth0" accept
        ip protocol icmp accept

        # DNS
        udp dport 53 accept
        tcp dport 53 accept

        # HTTP/HTTPS
        tcp dport { 80, 443 } accept

        # NTP
        udp dport 123 accept

        # Git SSH
        tcp dport 22 accept

        # Mullvad/Wireguard
        #oifname "wg0-mullvad" accept

        counter log prefix "nftables-output-drop: " flags all
        drop
      }
    }
  '';
}
