{ inputs, ... }:

{
  imports = [
    # Home Manager
    inputs.home-manager.nixosModules.home-manager
    {
      home-manager.useGlobalPkgs = true;
      home-manager.useUserPackages = true;
    }

    # External
    inputs.lanzaboote.nixosModules.lanzaboote
    (fetchTarball "https://github.com/nix-community/nixos-vscode-server/tarball/master")
  ];
}