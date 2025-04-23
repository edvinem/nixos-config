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
      ];

    in {
      packages.x86_64-linux.default = pkgs.hello;

      nixosConfigurations = {
        lenovo = nixpkgs.lib.nixosSystem {
          inherit system;
          modules = myCommonModules ++ [
            ./home/auth/auto-login-elliot.nix
            ./hosts/lenovo/configuration.nix
            {
              home-manager.useUserPackages = true;
              home-manager.useGlobalPkgs = true;
              home-manager.backupFileExtension = "backup";
              home-manager.users.elliot = import ./home/elliot.nix {
                inherit pkgs lib;
                hostname = "lenovo";
              };
            }
          ];
        };

        nvidiahost = nixpkgs.lib.nixosSystem {
          inherit system;
          modules = myCommonModules ++ [
            ./modules/nvidia.nix
            ./home/auth/auto-login-elliot.nix
            ./hosts/nvidiahost/configuration.nix
            {
              home-manager.useUserPackages = true;
              home-manager.useGlobalPkgs = true;
              home-manager.backupFileExtension = "backup";
              home-manager.users.elliot = import ./home/elliot.nix {
                inherit pkgs lib;
                hmLib = home-manager.lib;
                hostname = "nvidiahost";
              };
            }
          ];
        };
      };
    };



}