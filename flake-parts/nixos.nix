{ inputs, ... }:
{
  flake.nixosConfigurations = {
    onyx = inputs.nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = import ../hosts/onyx/default.nix { inherit inputs; };
    };

    cobalt = inputs.nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = import ../hosts/cobalt/default.nix { inherit inputs; };
    };

    topaz = inputs.nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = import ../hosts/topaz/default.nix { inherit inputs; };
    };

  };
}
