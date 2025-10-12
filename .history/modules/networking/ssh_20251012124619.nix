{ lib, config, pkgs, ... }:

with lib;

{
  options.networking.ssh.enable = mkEnableOption "Enable and configure OpenSSH server and agent.";

  config = mkIf config.networking.ssh.enable {
    services.openssh = {
      enable = true;
      settings = {
        PermitRootLogin = "no";
        PasswordAuthentication = false;
      };

      hostKeys = [
        path = "~/.ssh/id_ed25519.pub";
        type = "ed25519";
      ];


    };

    programs.ssh.startAgent = true;
  };
}

