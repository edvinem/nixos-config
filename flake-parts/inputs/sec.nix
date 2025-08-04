{
  sops-nix.url = "github:Mic92/sops-nix";

  agenix = {
    url = "github:ryantm/agenix";
    inputs = {
      nixpkgs.follows = "nixpkgs-small";
      home-manager.follows = "home-manager";
      darwin.follows = "";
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
