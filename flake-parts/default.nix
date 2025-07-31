{ inputs, lib, ... }:

{
  systems = [ "x86_64-linux" "aarch64-linux" ];

  perSystem = { pkgs, system, ... }: {
    # Formatting
    formatter = pkgs.alejandra;

    devShells.default = pkgs.mkShell {
      packages = [ pkgs.nh pkgs.alejandra pkgs.treefmt ];
    };

    treefmt.config = {
      projectRootFile = "flake.nix";
      programs.alejandra.enable = true;
    };

    # Home Manager: shared config + host-specific overlays
    homeConfigurations = {
      elliot-lenovo = inputs.home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        modules = [
          inputs.stylix.homeManagerModules.stylix
          ../home/elliot/common.nix
          ../home/elliot/hosts/lenovo.nix
        ];
      };

      elliot-raedonhost = inputs.home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        modules = [
          inputs.stylix.homeManagerModules.stylix
          ../home/elliot/common.nix
          ../home/elliot/hosts/raedonhost.nix
        ];
      };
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
            inputs.stylix.nixosModules.stylix
            inputs.sops-nix.nixosModules.sops
            inputs.nh.nixosModule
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
            inputs.stylix.nixosModules.stylix
            inputs.sops-nix.nixosModules.sops
            inputs.nh.nixosModule
          ]
          ++ builtins.map (path: import (../modules/default + "/${path}"))
               (builtins.filter (f: lib.hasSuffix ".nix" f)
                 (builtins.attrNames (builtins.readDir ../modules/default)));
      };
    };
  };
}