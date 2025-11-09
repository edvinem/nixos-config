{ config, lib, pkgs, ... }:

{
  system.stateVersion = "25.05";
  time.timeZone = "Europe/Stockholm";
  i18n.defaultLocale = "sv_SE.UTF-8";

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 30d";
  };

  nix.nixPath = [
    "nixpkgs=/nix/var/nix/profiles/per-user/root/channels/nixos"
    "nixos-config=/etc/nixos/configuration.nix"
  ];

  nix.channel.enable = true;

  environment.systemPackages = with pkgs; [
    vim curl wget htop tree tmux git
  ];

  services.openssh = {
    enable = true;
    settings = {
      PermitRootLogin = "prohibit-password";
      PasswordAuthentication = false;
    };
  };

  users.users.mixuser = {
    isNormalUser = true;
    uid = 1000;
    home = "/home/mixuser";
    shell = pkgs.bash;
    group = "mixuser";
  };
  users.groups.mixuser.gid = 1000;

  virtualisation.docker = {
    enable = lib.mkDefault false;
    enableOnBoot = true;
    autoPrune.enable = true;
    autoPrune.dates = "weekly";
  };

  programs.bash.enable = true;
}