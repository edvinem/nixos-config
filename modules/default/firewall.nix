{ config, lib, pkgs, ... }:

{
  networking.nftables.enable = true;
  networking.firewall.enable = false; # disable legacy iptables
  networking.interfaces.wg0-mullvad = { }; # first time creating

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

        # Loopback and established
        iif "lo" accept
        ct state established,related accept

        # Ping
        ip protocol icmp accept

        # Ssh
        # tcp dport 22 accept

        # Allow Deluge (wg) incoming 
        #iif "wg0-mullvad" accept
        #iif "wg0-mullvad" udp dport 6881 accept
        #iif "wg0-mullvad" tcp dport 6881 accept

  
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

        # ICMP (t.ex. ping)
        ip protocol icmp accept 
  
        # Allow DNS
        udp dport 53 accept
        tcp dport 53 accept

        # Allow HTTP/HTTPS
        tcp dport { 80, 443 } accept

        # Optional: NTP (for time sync)
        udp dport 123 accept

        # Git SSH
        tcp dport 22 accept  

        # Wireguard
        #oif "wg0-mullvad" accept

        # Log
        #counter log prefix "nftables-output-drop: " flags all
        drop
      }
    }
  '';
}
