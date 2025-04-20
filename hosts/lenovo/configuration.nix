{ config, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
  ];

  system.nixos.tags = [ "force-rebuild-003" ];
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # CPU
  powerManagement.cpuFreqGovernor = "performance";
  services.xserver.enable = true;

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  services.pulseaudio.enable = false;
  services.pipewire = {
    enable = true;
    audio.enable = true;
    pulse.enable = true;
    alsa = {
      enable = true;
      support32Bit = true;
    };
    jack.enable = true;
  };

  networking.hostName = "lenovo";
  networking.networkmanager.enable = true;

  time.timeZone = "Europe/Stockholm";

  i18n.defaultLocale = "sv_SE.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "sv_SE.UTF-8";
    LC_IDENTIFICATION = "sv_SE.UTF-8";
    LC_MEASUREMENT = "sv_SE.UTF-8";
    LC_MONETARY = "sv_SE.UTF-8";
    LC_NAME = "sv_SE.UTF-8";
    LC_NUMERIC = "sv_SE.UTF-8";
    LC_PAPER = "sv_SE.UTF-8";
    LC_TELEPHONE = "sv_SE.UTF-8";
    LC_TIME = "sv_SE.UTF-8";
  };

  services.xserver.xkb = {
    layout = "se";
    variant = "";
  };
  
  console.keyMap = "sv-latin1";

  users.users.elliot = {
    isNormalUser = true;
    description = "elliot";
    extraGroups = [ "networkmanager" "wheel" ];
    packages = with pkgs; [ ];
    shell = pkgs.zsh;
  };
  
  services.getty.autologinUser = "elliot";

  nixpkgs.config.allowUnfree = true;

  programs = {
    zsh.enable = true;
    git.enable = true;
    ssh.startAgent = true;
  };

  system.stateVersion = "24.11";
}
