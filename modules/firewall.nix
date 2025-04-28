{ config, lib, pkgs, ... }:

{
  networking.nftables.enable = true;
  networking.firewall.enable = false; # disable legacy iptables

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
        tcp dport 22 accept # SSH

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

        # Allow DNS
        udp dport 53 accept
        tcp dport 53 accept

        # Allow HTTP/HTTPS
        tcp dport { 80, 443 } accept

        # Optional: NTP (for time sync)
        udp dport 123 accept

        # Git SSH
        tcp dport 22 accept  

        # Log
        counter log prefix "nftables-output-drop: " flags all
        drop
      }
    }
  '';
}
