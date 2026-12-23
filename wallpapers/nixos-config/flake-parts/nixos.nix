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
	      { nixpkgs.config.allowUnfree = true; }
        {
          home-manager = {
            useGlobalPkgs = true;
            useUserPackages = true;
            # Move pre-existing files aside (e.g. a hyprland.conf Hyprland wrote itself)
            # instead of aborting the whole activation with "would be clobbered".
            backupFileExtension = "hm-backup";
            overwriteBackup = true;
            extraSpecialArgs = { inherit inputs; };
            sharedModules = [ 
              (inputs.stylix.homeModules.stylix or inputs.stylix.homeManagerModules.stylix) 
              inputs.spicetify-nix.homeManagerModules.default
            ];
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
              { nixpkgs.config.allowUnfree = true; }
        {
          home-manager = {
            useGlobalPkgs = true;
            useUserPackages = true;
            # Move pre-existing files aside (e.g. a hyprland.conf Hyprland wrote itself)
            # instead of aborting the whole activation with "would be clobbered".
            backupFileExtension = "hm-backup";
            overwriteBackup = true;
            extraSpecialArgs = { inherit inputs; };
            sharedModules = [ 
              (inputs.stylix.homeModules.stylix or inputs.stylix.homeManagerModules.stylix) 
              inputs.spicetify-nix.homeManagerModules.default
            ];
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
        inputs.home-manager.nixosModules.home-manager
        {
          home-manager = {
            useGlobalPkgs = true;
            useUserPackages = true;
            # Move pre-existing files aside (e.g. a hyprland.conf Hyprland wrote itself)
            # instead of aborting the whole activation with "would be clobbered".
            backupFileExtension = "hm-backup";
            overwriteBackup = true;
            extraSpecialArgs = { inherit inputs; };
            sharedModules = [];
            users.nixuser = import ../hosts/topaz/home.nix;
          };
        }
      ];
    };

    jade = inputs.nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { inherit inputs; };
      modules = [
        ../hosts/jade/hardware.nix
        ../hosts/jade/system.nix
        inputs.stylix.nixosModules.stylix
        inputs.home-manager.nixosModules.home-manager
	      { nixpkgs.config.allowUnfree = true; }
        {
          home-manager = {
            useGlobalPkgs = true;
            useUserPackages = true;
            # Move pre-existing files aside (e.g. a hyprland.conf Hyprland wrote itself)
            # instead of aborting the whole activation with "would be clobbered".
            backupFileExtension = "hm-backup";
            overwriteBackup = true;
            extraSpecialArgs = { inherit inputs; };
            sharedModules = [ 
              (inputs.stylix.homeModules.stylix or inputs.stylix.homeManagerModules.stylix) 
              inputs.spicetify-nix.homeManagerModules.default
            ];
            users.elliot = import ../hosts/jade/home.nix;
          };
        }
      ];
    };
  };
}
