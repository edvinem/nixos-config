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
      }) // {
        nixosConfigurations = {
          lenovo = nixpkgs.lib.nixosSystem {
            system = "x86_64-linux";
            modules = [
              ./hosts/lenovo/configuration.nix
              stylix.nixosModules.stylix
              home-manager.nixosModules.home-manager
              {
                home-manager.useUserPackages = true;
                home-manager.useGlobalPkgs = true;
                home-manager.users.elliot = import ./hosts/lenovo/home.nix;
                home-manager.backupFileExtension = "backup";
              }
            ];
          };

          nvidiahost = nixpkgs.lib.nixosSystem {
            system = "x86_64-linux";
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
                  config = {}; # or pass real config if needed
                  hyprDotfiles = ./hosts/nvidiahost/dotfiles/hypr;
                };
              }
            ];
          };
        };
      };
}
