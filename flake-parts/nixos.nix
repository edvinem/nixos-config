{ inputs, ... }:
{
  flake.nixosConfigurations = {
    onyx = inputs.nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { inherit inputs; };
      modules = [
        ../hosts/onyx/hardware.nix
        ../hosts/onyx/system.nix
        inputs.stylix.nixosModules.stylix
        inputs.home-manager.nixosModules.home-manager
        {
          home-manager = {
            useGlobalPkgs = true;
            useUserPackages = true;
            extraSpecialArgs = { inherit inputs; };
            sharedModules = [ inputs.stylix.homeManagerModules.stylix ];
            users.elliot = import ../hosts/onyx/home.nix;
          };
        }
      ];
    };

    cobalt = inputs.nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { inherit inputs; };
      modules = [
        ../hosts/cobalt/hardware.nix
        ../hosts/cobalt/system.nix

        inputs.stylix.nixosModules.stylix
        inputs.home-manager.nixosModules.home-manager
        {
          home-manager = {
            useGlobalPkgs = true;
            useUserPackages = true;
            extraSpecialArgs = { inherit inputs; };
            sharedModules = [ inputs.stylix.homeManagerModules.stylix ];
            users.elliot = import ../hosts/cobalt/home.nix;
          };
        }
      ];
    };

    topaz = inputs.nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { inherit inputs; };
      modules = [
        ../hosts/topaz/hardware.nix
        ../hosts/topaz/system.nix
        
        inputs.stylix.nixosModules.stylix
        inputs.home-manager.nixosModules.home-manager
        {
          home-manager = {
            useGlobalPkgs = true;
            useUserPackages = true;
            extraSpecialArgs = { inherit inputs; };
            sharedModules = [ inputs.stylix.homeManagerModules.stylix ];
            users.elliot = import ../hosts/topaz/home.nix;
          };
        }
      ];
    };
  };
}