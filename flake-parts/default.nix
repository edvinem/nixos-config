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

      numenor = inputs.nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = import ../hosts/numenor { inherit inputs; };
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

      "elliot-numenor" = inputs.home-manager.lib.homeManagerConfiguration {
        pkgs = import inputs.nixpkgs {
          system = "x86_64-linux";
          config.allowUnfree = true;
        };

        modules = [
          inputs.stylix.homeManagerModules.stylix
          ../home/elliot.nix
          # Import autologin in home.nix and make let hostname to keep one homeConfig
          ../home/auth/auto-login.nix
          ../hosts/numenor/home.nix
        ];
      };
    };
  };
}
