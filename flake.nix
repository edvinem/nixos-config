{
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
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };
      lib = pkgs.lib;

      myCommonModules = [
        ./modules/default-system.nix
        ./modules/sound.nix
        ./modules/hyprland.nix
        ./modules/firewall.nix
        ./modules/ssh.nix
        ./modules/selinux.nix
        ./modules/common-packages.nix
        stylix.nixosModules.stylix
        home-manager.nixosModules.home-manager
        {
          home-manager.useUserPackages = true;
          home-manager.useGlobalPkgs = true;
        }
      ];

    in {
      packages.x86_64-linux.default = pkgs.hello;

      nixosConfigurations = {
        lenovo = nixpkgs.lib.nixosSystem {
          inherit system;
          modules = myCommonModules ++ [
            ./home/auth/auto-login-elliot.nix
            ./hosts/lenovo/configuration.nix
          ];
        };

        nvidiahost = nixpkgs.lib.nixosSystem {
          inherit system;
          modules = myCommonModules ++ [
            ./modules/nvidia.nix
            ./home/auth/auto-login-elliot.nix
            ./hosts/nvidiahost/configuration.nix
          ];
        };
      };

      homeConfigurations = {
        elliot = home-manager.lib.homeManagerConfiguration {
          inherit pkgs;
          modules = [ ./home/elliot.nix ];
          extraSpecialArgs = {
            inherit lib;
            hostname = "nvidiahost"; # or dynamically assign this
          };
        };
      };
    };
}
