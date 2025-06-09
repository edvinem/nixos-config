{ inputs, config, lib, ... }:

{
  systems = [ "x86_64-linux" "aarch64-linux" ];

  imports = [];

  flake = {
    nixosConfigurations = {
      lenovo = lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          ./hosts/lenovo/configuration.nix
          ./modules/defaults

          inputs.home-manager.nixosModules.home-manager
          inputs.stylix.nixosModules.stylix
          inputs.sops-nix.nixosModules.sops

          {
            home-manager.useUserPackages = true;
            home-manager.useGlobalPkgs = true;
            home-manager.backupFileExtension = "backup";
            home-manager.users.elliot = import ../home/elliot.nix {
              pkgs = inputs.nixpkgs.legacyPackages.x86_64-linux;
              lib = inputs.nixpkgs.lib;
              hmLib = inputs.home-manager.lib;
              hostname = "lenovo";
            };
          }
        ] ++ (builtins.attrValues (lib.evalModules {
          modules = builtins.map (path: import path) (lib.filesystem.listFiles ./modules);
        })).config.modules;
      };

      raedonhost = lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          ./home/auth/auto-login-elliot.nix
          ./hosts/raedonhost/configuration.nix
          ./modules/defaults

          inputs.home-manager.nixosModules.home-manager
          inputs.stylix.nixosModules.stylix
          inputs.sops-nix.nixosModules.sops

          {
            home-manager.useUserPackages = true;
            home-manager.useGlobalPkgs = true;
            home-manager.backupFileExtension = "backup";
            home-manager.users.elliot = import ../home/elliot.nix {
              pkgs = inputs.nixpkgs.legacyPackages.x86_64-linux;
              lib = inputs.nixpkgs.lib;
              hmLib = inputs.home-manager.lib;
              hostname = "raedonhost";
            };
          }
        ] ++ (builtins.attrValues (lib.evalModules {
          modules = builtins.map (path: import path) (lib.filesystem.listFiles ./modules/defaults);
        })).config.modules;
      };
    };

    homeConfigurations.elliot = import ../home/elliot.nix {
      pkgs = inputs.nixpkgs.legacyPackages.x86_64-linux;
      lib = inputs.nixpkgs.lib;
      hmLib = inputs.home-manager.lib;
      hostname = "generic";
    };
  };

  perSystem = { pkgs, ... }: {
    # Här kan du senare lägga till t.ex. devShells, formatter, etc.
  };
}
