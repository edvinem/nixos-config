{ inputs, ... }:
{
  flake.nixosConfigurations = {
    onyx = inputs.nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = import ../hosts/onyx/default.nix { inherit inputs; };
    };
  };
}
