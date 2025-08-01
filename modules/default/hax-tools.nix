{ config, pkgs, lib, ... }:

let
  # Optional: unfree packages (like Burp Suite)
  unfreePkgs = import <nixpkgs> {
    inherit (pkgs) system;
    config.allowUnfree = true;
  };
in
{
  options.security.hax-tools.enable = lib.mkEnableOption "Enable common pentesting & haxing tools";

  config = lib.mkIf config.security.hack-tools.enable {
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

      # Web app testing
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

    # Optional: allow raw socket capture for Wireshark without sudo
    users.groups.wireshark = { };
    users.users.${config.users.users.root.name}.extraGroups = [ "wireshark" ];
  };
}
