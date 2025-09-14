{ inputs, ... }:
{
  flake.homeConfigurations = {
    "elliot-onyx" = inputs.home-manager.lib.homeManagerConfiguration {
      pkgs = import inputs.nixpkgs {
        system = "x86_64-linux";
        config.allowUnfree = true;
      };
      modules = [
        ../home/elliot.nix
        ../hosts/onyx/home.nix
      ];
    };

    "elliot-cobalt" = inputs.home-manager.lib.homeManagerConfiguration {
      pkgs = import inputs.nixpkgs {
        system = "x86_64-linux";
        config.allowUnfree = true;
      };
      modules = [
        ../home/elliot.nix
        ../hosts/cobalt/home.nix
      ];
    };

  };
}
