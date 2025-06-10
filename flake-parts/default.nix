{ inputs, lib, ... }:

{
  systems = [ "x86_64-linux" "aarch64-linux" ];

  flake = {
    nixosConfigurations = {
      lenovo = inputs.nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules =
          [
            ../hosts/lenovo/configuration.nix

            # Externa moduler
            inputs.home-manager.nixosModules.home-manager
            inputs.stylix.nixosModules.stylix
            inputs.sops-nix.nixosModules.sops

            # Home Manager
            {
              home-manager.useUserPackages = true;
              home-manager.useGlobalPkgs = true;
              home-manager.backupFileExtension = "backup";
              home-manager.users.elliot = import ../home/elliot.nix {
                pkgs = import inputs.nixpkgs {
                  system = "x86_64-linux";
                  config.allowUnfree = true;
                };
                lib = inputs.nixpkgs.lib;
                hmLib = inputs.home-manager.lib;
                hostname = "lenovo";
              };
            }
          ]
          ++ builtins.map (path: import (../modules/default + "/${path}"))
               (builtins.filter (f: lib.hasSuffix ".nix" f)
                 (builtins.attrNames (builtins.readDir ../modules/default)));
      };

      raedonhost = inputs.nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules =
          [
            ../home/auth/auto-login-elliot.nix
            ../hosts/raedonhost/configuration.nix

            inputs.home-manager.nixosModules.home-manager
            inputs.stylix.nixosModules.stylix
            inputs.sops-nix.nixosModules.sops

            {
              home-manager.useUserPackages = true;
              home-manager.useGlobalPkgs = true;
              home-manager.backupFileExtension = "backup";
              home-manager.users.elliot = import ../home/elliot.nix {
                pkgs = import inputs.nixpkgs {
                  system = "x86_64-linux";
                  config.allowUnfree = true;
                };
                lib = inputs.nixpkgs.lib;
                hmLib = inputs.home-manager.lib;
                hostname = "raedonhost";
              };
            }
          ]
          ++ builtins.map (path: import (../modules/default + "/${path}"))
               (builtins.filter (f: lib.hasSuffix ".nix" f)
                 (builtins.attrNames (builtins.readDir ../modules/default)));
      };
    };

    homeConfigurations.elliot = import ../home/elliot.nix {
      pkgs = import inputs.nixpkgs {
        system = "x86_64-linux";
        config.allowUnfree = true;
      };
      lib = inputs.nixpkgs.lib;
      hmLib = inputs.home-manager.lib;
      hostname = "generic";
    };
  };

  perSystem = { pkgs, ... }: {
    # devShells.default = pkgs.mkShell {
    #   packages = with pkgs; [ git alejandra nh ripgrep jq eza ];
    # };
    # formatter = pkgs.alejandra;
  };
}
