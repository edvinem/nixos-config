{
  systems.url = "github:nix-systems/default-linux";
  nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  nixpkgs-small.url = "github:NixOS/nixpkgs/nixos-unstable-small";
  
  flake-parts = {
    url = "github:hercules-ci/flake-parts";
    inputs.nixpkgs-lib.follows = "nixpkgs";
  };
  
  flake-utils = {
    url = "github:numtide/flake-utils";
    inputs.systems.follows = "systems";
  };
  
  nixos-hardware.url = "github:nixos/nixos-hardware";
  
  flake-compat = {
    url = "github:edolstra/flake-compat";
    flake = false;
  };
  
  home-manager = {
    url = "github:nix-community/home-manager";
    inputs.nixpkgs.follows = "nixpkgs";
  };
}