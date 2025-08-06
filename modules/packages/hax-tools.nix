{ config, pkgs, lib, ... }:

{
  options.security.hax-tools.enable = lib.mkEnableOption "Enable common pentesting & haxing tools";

  config = lib.mkIf config.security.hax-tools.enable {
    environment.systemPackages = with pkgs; [
      # Network analysis
      nmap
      wireshark
      tcpdump
      netcat
      traceroute
      masscan

      # Wireless attacks
      aircrack-ng
      bettercap
      kismet

      # Exploitation frameworks
      metasploit

      # Web app testingg
      (unfreePkgs.burp) # Burp Suite CE (requires unfree enabled)
      zaproxy

      # Password attacks
      hashcat
      john
      hydra

      # Recon
      whatweb
      dirb
      gobuster
      sublist3r
      amass

      # Misc hacking utils
      sqlmap
      ettercap
      socat
      dnsenum
      sslscan
    ];

    # allow raw socket capture for Wireshark without sudo
    #users.groups.wireshark = { };
    #users.users.${config.users.users.root.name}.extraGroups = [ "wireshark" ];
  };
}
