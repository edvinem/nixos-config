{ config, pkgs, lib, ... }:

{
  options.selinux.enable = lib.mkEnableOption "Enable SELinux support";

  config = lib.mkIf config.selinux.enable {
    boot.kernelParams = [ "security=selinux" ];

    boot.kernelPatches = [
      {
        name = "selinux-config";
        patch = null;
        extraConfig = ''
          SECURITY_SELINUX y
          SECURITY_SELINUX_BOOTPARAM n
          SECURITY_SELINUX_DISABLE n
          SECURITY_SELINUX_DEVELOP y
          SECURITY_SELINUX_AVC_STATS y
          SECURITY_SELINUX_CHECKREQPROT_VALUE 0
          DEFAULT_SECURITY_SELINUX n
        '';
      }
    ];

    environment.systemPackages = with pkgs; [ policycoreutils ];

    systemd.package = pkgs.systemd.override {
      withSelinux = true;
    };
  };
}
