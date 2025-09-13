{ lib, config, ... }:

with lib;

{
  options.system.sound.enable = mkEnableOption "Enable sound support.";

  config = mkIf config.system.sound.enable {
    sound.enable = true;

    hardware.pulseaudio.enable = false; # legacy
    services.pipewire = {
      enable = true;
      alsa.enable = true;
      pulse.enable = true;
    };

    # services.xserver.enable = true;
    # services.xserver.desktopManager.xterm.enableBell = false;
  };
}
