{
  alejandra = {
    url = "github:kamadorueda/alejandra/3.0.0";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  treefmt-nix = {
    url = "github:numtide/treefmt-nix";
    inputs.nixpkgs.follows = "nixpkgs-small";
  };

  devshell = {
    url = "github:numtide/devshell";
    inputs.nixpkgs.follows = "nixpkgs-small";
  };

  git-hooks = {
    url = "github:cachix/pre-commit-hooks.nix";
    inputs = {
      nixpkgs.follows = "nixpkgs-small";
      flake-compat.follows = "flake-compat";
    };
  };

  nil = {
    url = "github:oxalica/nil";
    inputs = {
      nixpkgs.follows = "nixpkgs-small";
      rust-overlay.follows = "rust-overlay";
    };
  };

  rust-overlay = {
    url = "github:oxalica/rust-overlay";
    inputs.nixpkgs.follows = "nixpkgs-small";
  };

  nh = {
    url = "github:viperML/nh";
    inputs.nixpkgs.follows = "nixpkgs-small";
  };
}
