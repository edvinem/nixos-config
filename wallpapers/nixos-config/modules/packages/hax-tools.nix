{ config, pkgs, lib, ... }:

{
  options.packages.hax-tools.enable = lib.mkEnableOption "Enable common pentesting & haxing tools";

  config = lib.mkIf config.packages.hax-tools.enable {
    environment.systemPackages = with pkgs; [
      # For wifi-ap
      bandwhich

      # Network analysis
      nmap
      wireshark
      tcpdump
      netcat
      traceroute
      wavemon
      masscan

      # Wireless attacks
      aircrack-ng
      bettercap
      kismet

      # Exploitation frameworks
      metasploit

      # Web app testingg
      burp # Burp Suite CE (requires unfree enabled)

      # Password attacks
      hashcat
      john
      # hydra

      # Recon
      whatweb
      dirb
      gobuster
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
