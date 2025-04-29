{
  inputs = {
    # Package
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    # Modules
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    stylix.url = "github:danth/stylix";
    sops-nix.url = "github:Mic92/sops-nix";

    # Utilities
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = inputs@{ self, nixpkgs, home-manager, stylix, sops-nix, flake-utils, ... }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };

      lib = pkgs.lib;

      myCommonModules = [
        ./modules/default-system.nix
        ./modules/sound.nix
        ./modules/hyprland.nix
        ./modules/firewall.nix
        ./modules/ssh.nix
        ./modules/selinux.nix
        ./modules/common-packages.nix
        ./modules/mullvad.nix
        
        home-manager.nixosModules.home-manager
        stylix.nixosModules.stylix
        sops-nix.nixosModules.sops
      ];

    in {
      packages.x86_64-linux.default = pkgs.hello;

      nixosConfigurations = {
        lenovo = nixpkgs.lib.nixosSystem {
          inherit system;
          extraSpecialArgs = { hostname = "lenovo"; };
          modules = myCommonModules ++ [
            ./hosts/lenovo/configuration.nix
            {
              home-manager.useUserPackages = true;
              home-manager.useGlobalPkgs = true;
              home-manager.backupFileExtension = "backup";
              home-manager.users.elliot = import ./home/elliot.nix {
                inherit pkgs lib;
                hmLib = home-manager.lib;
                hostname = "lenovo";
              };
            }
          ];
        };

        nvidiahost = nixpkgs.lib.nixosSystem {
          inherit system;
          modules = myCommonModules ++ [
            ./home/auth/auto-login-elliot.nix
            ./hosts/nvidiahost/configuration.nix
            {
              home-manager.useUserPackages = true;
              home-manager.useGlobalPkgs = true;
              home-manager.backupFileExtension = "backup";
              home-manager.users.elliot = import ./home/elliot.nix {
                inherit pkgs lib;
                hmLib = home-manager.lib;
                hostname = "nvidiahost";
              };
            }
          ];
        };
      };
    };

}
