{
  stylix = {
    url = "github:danth/stylix";
    inputs.nixpkgs.follows = "nixpkgs";
    inputs.home-manager.follows = "home-manager";
  };

  # Hyprland ecosystem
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

  # Desktop applications
  ags = {
    url = "github:Aylur/ags";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  spicetify-nix = {
    url = "github:Gerg-L/spicetify-nix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  wallpkgs = {
    url = "github:NotAShelf/wallpkgs";
    inputs.nixpkgs.follows = "nixpkgs-small";
  };

  nix-gaming.url = "github:fufexan/nix-gaming";
}