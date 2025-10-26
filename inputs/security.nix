{
  sops-nix = {
    url = "github:Mic92/sops-nix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  lanzaboote = {
    url = "github:nix-community/lanzaboote/v0.4.1";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  agenix = {
    url = "github:ryantm/agenix";
    inputs = {
      nixpkgs.follows = "nixpkgs-small";
      home-manager.follows = "home-manager";
    };
  };

  deploy-rs = {
    url = "github:serokell/deploy-rs";
    inputs = {
      nixpkgs.follows = "nixpkgs-small";
      utils.follows = "flake-utils";
      flake-compat.follows = "flake-compat";
    };
  };

  atticd = {
    url = "github:zhaofengli/attic";
    inputs.nixpkgs.follows = "nixpkgs-small";
  };
}