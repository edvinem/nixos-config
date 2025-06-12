{ config, pkgs, ... }:

{
  programs.hyprland = {
    enable = true;
    xwayland.enable = true;

    # settings = {
    #   # === BLUR ===
    #   decoration = {
    #     blur = {
    #       enabled = true;
    #       size = 10;
    #       passes = 3;
    #       vibrancy = 0.25;
    #       new_optimizations = true;
    #       ignore_opacity = false;
    #     };
    #     drop_shadow = true;
    #     shadow_range = 20;
    #     shadow_render_power = 3;
    #     shadow_ignore_window = true;
    #     rounding = 10;
    #   };

    #   # === GENERAL WINDOWRULES ===
    #   windowrulev2 = [
    #     # Kitty - fully readable
    #     "opacity 1.0 1.0, class:^(kitty)$"
    #     # Firefox - semi transparent
    #     "opacity 0.8 0.8, class:^(firefox)$"
    #     # Code - semi transparent
    #     "opacity 0.8 0.8, class:^(code)$"
    #     # Spotify - semi transparent
    #     "opacity 0.8 0.8, class:^(Spotify)$"
    #     # Discord (example)
    #     "opacity 0.85 0.85, class:^(vesktop)$"
    #   ];

    #   # === ANIMATION (optional god-mode)
    #   animations = {
    #     enabled = true;
    #     bezier = [
    #       "ease, 0.10, 0.9, 0.1, 1.0"
    #     ];
    #     animation = [
    #       "windows, 1, 7, ease"
    #       "fade, 1, 7, ease"
    #       "workspaces, 1, 6, ease"
    #     ];
    #   };

    #   # === OPTIONAL: make sure your active border is also nice:
    #   general = {
    #     "border_size" = 3;
    #     "active_border_color" = "rgba(88ccffcc)";
    #     "inactive_border_color" = "rgba(00000088)";
    #   };
    # };
  };

  # Optional: greetd
  #services.greetd = {
  #  enable = true;
  #  settings = {
  #    initial_session = {
  #      command = "${pkgs.hyprland}/bin/Hyprland";
  #      user = "elliot";
  #    };
  #    default_session = {
  #      command = ''${pkgs.greetd.tuigreet}/bin/tuigreet --remember --remember-session --asterisks --time'';
  #      user = "greeter";
  #    };
  #  };
  #s};

  xdg.portal.enable = true;
  xdg.portal.extraPortals = [ pkgs.xdg-desktop-portal-hyprland ];
}
