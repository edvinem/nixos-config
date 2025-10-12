{ lib, config, ... }:

with lib;

{
  options.system.sound.enable = mkEnableOption "Enable sound support.";

  config = mkIf config.system.sound.enable {
    hardware.alsa.enable = lib.mkForce true;

    hardware.pulseaudio.enable = false; # legacy
    services.pipewire = {
      enable = lib.mkForce true;
      alsa.enable = lib.mkForce true;
      pulse.enable = lib.mkForce true;
    };

    # services.xserver.enable = true;
    # services.xserver.desktopManager.xterm.enableBell = false;
  };
}
