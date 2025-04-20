{ config, pkgs, ... }:

{
  programs.hyprland = {
    enable = true;
    xwayland.enable = true;
  };

  # GreetD for Hyprland
  services.greetd = {
    enable = true;
    settings = {
      initial_session = {
        command = "${pkgs.hyprland}/bin/Hyprland";
        user = "elliot";
      };
      default_session = {
        command = ''${pkgs.greetd.tuigreet}/bin/tuigreet \
                    --remember \
                    --remember-session \
                    --asterisks \
                    --time '';
        user = "greeter";
      };
    };
  };
  
  # Fix för electron-appar (behåll detta även om det också finns i home)
  environment.sessionVariables.NIXOS_OZONE_WL = "1";
}
