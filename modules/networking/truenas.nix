# TrueNAS shares over NFSv4, mounted under /mnt/nas/<share> when first opened.
# Boot never waits for the NAS, and an idle share is unmounted again.
{ lib, config, pkgs, ... }:

with lib;

let
  cfg = config.networking.truenas;
in
{
  options.networking.truenas = {
    enable = mkEnableOption "TrueNAS NFS mounts under /mnt/nas";

    host = mkOption {
      type = types.str;
      example = "10.10.100.100";
    };

    pool = mkOption {
      type = types.str;
      default = "/mnt/mainpool";
      description = "Path of the pool on the NAS. A share is exported as <pool>/<name>.";
    };

    shares = mkOption {
      type = types.attrsOf (types.enum [ "ro" "rw" ]);
      default = { };
      example = { media = "rw"; pictures = "ro"; };
    };

    user = mkOption {
      type = types.str;
      default = "elliot";
      description = "Gets the trustgroup, which owns the shares.";
    };

    gid = mkOption {
      type = types.int;
      default = 3000;
      description = "Group id of trustgroup on the NAS. NFS with sec=sys compares numbers, not names.";
    };
  };

  config = mkIf cfg.enable {
    boot.supportedFilesystems.nfs = true;

    users.groups.trustgroup.gid = cfg.gid;
    users.users.${cfg.user}.extraGroups = [ "trustgroup" ];

    fileSystems = mapAttrs' (name: mode: nameValuePair "/mnt/nas/${name}" {
      device = "${cfg.host}:${cfg.pool}/${name}";
      fsType = "nfs4";
      options = [
        mode
        "nfsvers=4.2"
        "noatime"
        "nosuid"
        "nodev"
        "_netdev"
        "nofail"
        "noauto"
        "x-systemd.automount"
        "x-systemd.idle-timeout=10min"
        "x-systemd.mount-timeout=15s"
      ]
      # Read-only shares give an error when the NAS is gone. Writable ones wait for it
      # instead ("hard", the default), because giving up can corrupt a file being written.
      ++ optionals (mode == "ro") [ "soft" "timeo=100" "retrans=2" ];
    }) cfg.shares;
  };
}
