{ lib, config, ... }:

with lib;

{
  options.system.keyboard.enable = mkEnableOption "Enable keyboard and console locale settings.";

  config = mkIf config.system.keyboard.enable {
    services.xserver.xkb = {
      layout = "se";
      variant = "";
    };

    console.keyMap = "sv-latin1";
  };
}