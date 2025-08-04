{
  ndg = {
    url = "github:feel-co/ndg";
    inputs = {
      flake-parts.follows = "flake-parts";
      nixpkgs.follows = "nixpkgs-small";
    };
  };

  nyxpkgs.url = "github:NotAShelf/nyxpkgs";

  wrapper-manager = {
    url = "github:viperML/wrapper-manager";
    inputs.nixpkgs.follows = "nixpkgs";
  };
}
