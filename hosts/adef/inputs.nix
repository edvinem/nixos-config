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
    inputs.vscode-server.nixosModules.default  
    inputs.sops-nix.nixosModules.default  
  ];
}