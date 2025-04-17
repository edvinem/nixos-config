{
  description = "my nixos+hm by elliot";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    stylix.url = "github:danth/stylix";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, home-manager, flake-utils, stylix, ... }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };

    myCommonModules = [
      ./home/elliot.nix
      ./home/kitty.nix
      ./home/hyprland.nix
      ./modules/firewall.nix
      ./modules/ssh.nix
      ./modules/selinux.nix
      ./modules/hyprland.nix
      ./modules/common-packages.nix
      stylix.nixosModules.stylix
      home-manager.nixosModules.home-manager
    ];

    in
    {
      packages.x86_64-linux.default = pkgs.hello;

      nixosConfigurations = {
        lenovo = nixpkgs.lib.nixosSystem {
          inherit system;
          modules = myCommonModules ++ [
            ./hosts/lenovo/configuration.nix
            {
              home-manager.useUserPackages = true;
              home-manager.useGlobalPkgs = true;
              home-manager.backupFileExtension = "backup";
              home-manager.users.elliot = import ./hosts/lenovo/home.nix;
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
              home-manager.users.elliot = import ./hosts/nvidiahost/home.nix;
            }
          ];
        };
      };
    };
}
