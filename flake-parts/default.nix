{ inputs, lib, ... }:

{
  systems = [ "x86_64-linux" "aarch64-linux" ];

  perSystem = { pkgs, system, ... }: {
    formatter = pkgs.alejandra;

    devShells.default = pkgs.mkShell {
      packages = [ pkgs.nh pkgs.alejandra pkgs.treefmt ];
    };

  };

  flake = {
    nixosConfigurations = {
      lenovo = inputs.nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules =
          [
            ../hosts/lenovo/configuration.nix
            inputs.home-manager.nixosModules.home-manager
            #inputs.stylix.nixosModules.stylix
            inputs.sops-nix.nixosModules.sops
          ]
          ++ builtins.map (path: import (../modules/default + "/${path}"))
               (builtins.filter (f: lib.hasSuffix ".nix" f)
                 (builtins.attrNames (builtins.readDir ../modules/default)));
      };

      raedonhost = inputs.nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules =
          [
            ../hosts/raedonhost/configuration.nix
            inputs.home-manager.nixosModules.home-manager
            #inputs.stylix.nixosModules.stylix
            inputs.sops-nix.nixosModules.sops
          ]
          ++ builtins.map (path: import (../modules/default + "/${path}"))
               (builtins.filter (f: lib.hasSuffix ".nix" f)
                 (builtins.attrNames (builtins.readDir ../modules/default)));
      };
    };

    homeConfigurations = {
      elliot-lenovo = inputs.home-manager.lib.homeManagerConfiguration {
	pkgs = import inputs.nixpkgs {
  	  system = "x86_64-linux";
 	  config.allowUnfree = true;
	};
        modules = [
          inputs.stylix.homeManagerModules.stylix
          ../home/elliot.nix
          ../home/hosts/lenovo.nix
        ];
      };

      elliot-raedonhost = inputs.home-manager.lib.homeManagerConfiguration {
	pkgs = import inputs.nixpkgs {
 	  system = "x86_64-linux";
	  config.allowUnfree = true;
	};        
 	modules = [
          inputs.stylix.homeManagerModules.stylix
          ../home/elliot.nix
          ../home/hosts/raedonhost.nix
        ];
      };
    };
  };
}
