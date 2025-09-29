{ config, pkgs, lib, ... }:

{
  options.apparmor.enable = lib.mkEnableOption "Enable AppArmor";

  config = lib.mkIf config.apparmor.enable {
    security.lsm = [ "apparmor" ];
  };
}
