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
      angmar = inputs.nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = import ../hosts/angmar { inherit inputs; };
      };
    };

    homeConfigurations = {
      "elliot-angmar" = inputs.home-manager.lib.homeManagerConfiguration {
        pkgs = import inputs.nixpkgs {
          system = "x86_64-linux";
          config.allowUnfree = true;
        };

        modules = [
          ../home/elliot.nix
          ../hosts/angmar/home.nix
        ];
      };

      "elliot-raedonhost" = inputs.home-manager.lib.homeManagerConfiguration {
        pkgs = import inputs.nixpkgs {
          system = "x86_64-linux";
          config.allowUnfree = true;
        };

        modules = [
          inputs.stylix.homeManagerModules.stylix
          ../home/elliot.nix
          ../home/auth/auto-login-elliot.nix
          ../home/hosts/raedonhost.nix
        ];
      };
    };
  };
}
