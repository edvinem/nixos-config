{
  description = "my nixos+hm by elliot";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    stylix.url = "github:danth/stylix";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, home-manager, flake-utils, stylix, ... }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = import nixpkgs {
          inherit system;
          config.allowUnfree = true;
        };
      in {
        packages.default = pkgs.hello;
  
        nixosConfigurations = {
          lenovo = nixpkgs.lib.nixosSystem {
            inherit system;
            modules = [
              ./hosts/lenovo/configuration.nix
              stylix.nixosModules.stylix
              home-manager.nixosModules.home-manager
              {
                home-manager.useUserPackages = true;
                home-manager.useGlobalPkgs = true;
                home-manager.backupFileExtension = "backup";
                home-manager.users.elliot = import ./hosts/lenovo/home.nix;
              }
            ];
          };
  
          nvidiahost = nixpkgs.lib.nixosSystem {
            inherit system;
            modules = [
              ./hosts/nvidiahost/configuration.nix
              stylix.nixosModules.stylix
              home-manager.nixosModules.home-manager
              {
                home-manager.useUserPackages = true;
                home-manager.useGlobalPkgs = true;
                home-manager.backupFileExtension = "backup";
                home-manager.users.elliot = import ./hosts/nvidiahost/home.nix {
                  inherit pkgs;
                  config = {}; # optionally forward real config
                  hyprDotfiles = ./hosts/nvidiahost/dotfiles/hypr;
                };
              }
            ];
          };
        };
      });

}
