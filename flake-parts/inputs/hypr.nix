{
  hyprland.url = "git+https://github.com/hyprwm/Hyprland?submodules=1";
  xdg-portal-hyprland.url = "github:hyprwm/xdg-desktop-portal-hyprland";
  hyprpicker.url = "github:hyprwm/hyprpicker";

  hyprpaper = {
    url = "github:hyprwm/hyprpaper";
    inputs = {
      hyprlang.follows = "hyprland/hyprlang";
      nixpkgs.follows = "hyprland/nixpkgs";
      systems.follows = "hyprland/systems";
    };
  };

  hyprland-contrib = {
    url = "github:hyprwm/contrib";
    inputs.nixpkgs.follows = "hyprland/nixpkgs";
  };

  hyprland-plugins = {
    url = "github:hyprwm/hyprland-plugins";
    inputs.hyprland.follows = "hyprland";
  };
}
