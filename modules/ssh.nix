{ config, lib, pkgs, ... }:

{
  services.openssh = {
    enable = false;
    settings = {
      PermitRootLogin = "no";
      PasswordAuthentication = false;
    };
  };

  programsssh.startAgent = true;
}
