{ config, lib, pkgs, ... }:

{
  options.security.sec-tools.enable = lib.mkEnableOption "Enable god-mode host-based security tools";

  config = lib.mkIf config.security.sec-tools.enable {

    # Mandatory Access Control
    security.apparmor.enable = true;

    # Audit daemon
    services.auditd.enable = true;

    # ClamAV – antivirus
    services.clamav = {
      daemon.enable = true;
      updater.enable = true;
    };

    # Packages for integrity, rootkit & hardening
    environment.systemPackages = with pkgs; [
      aide
      lynis
      rkhunter
      wazuh-agent
    ];

    # Wazuh agent as a systemd service
    systemd.services.wazuh-agent = {
      description = "Wazuh Host-based Intrusion Detection Agent";
      wantedBy = [ "multi-user.target" ];
      after = [ "network.target" ];

      serviceConfig = {
        ExecStart = "${pkgs.wazuh-agent}/bin/wazuh-control start";
        ExecStop = "${pkgs.wazuh-agent}/bin/wazuh-control stop";
        Restart = "on-failure";
        User = "root";
      };
    };

    # Optional firewall rules (adjust ports)
    #networking.firewall.allowedTCPPorts = [ 1514 1515 ]; # Adjust for Wazuh manager
  };
}
