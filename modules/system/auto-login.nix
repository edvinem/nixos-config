{ lib, config, ... }:

with lib;

{
  options.system.autoLogin.enable = mkEnableOption "Enable TTY autologin for the system.";

  config = mkIf config.system.autoLogin.enable {
    services.getty.autologinUser = "elliot";

    services.displayManager.enable = lib.MkForce false; # Disable display manager if auto-login is enabled   
  };
}