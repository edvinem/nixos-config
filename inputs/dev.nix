{
  # Formatting and linting
  alejandra = {
    url = "github:kamadorueda/alejandra/3.0.0";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  treefmt-nix = {
    url = "github:numtide/treefmt-nix";
    inputs.nixpkgs.follows = "nixpkgs-small";
  };

  # Development shells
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

  # Rust toolchain
  rust-overlay = {
    url = "github:oxalica/rust-overlay";
    inputs.nixpkgs.follows = "nixpkgs-small";
  };

  nil = {
    url = "github:oxalica/nil";
    inputs = {
      nixpkgs.follows = "nixpkgs-small";
      rust-overlay.follows = "rust-overlay";
    };
  };

  nh = {
    url = "github:viperML/nh";
    inputs.nixpkgs.follows = "nixpkgs-small";
  };

  # Neovim
  nixvim = {
    url = "github:nix-community/nixvim";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  neovim-nightly = {
    url = "github:nix-community/neovim-nightly-overlay";
    inputs = {
      nixpkgs.follows = "nixpkgs-small";
      flake-parts.follows = "flake-parts";
      git-hooks.follows = "git-hooks";
    };
  };

  neovim-flake = {
    url = "github:NotAShelf/nvf";
    inputs = {
      nixpkgs.follows = "nixpkgs-small";
      flake-utils.follows = "flake-utils";
      flake-parts.follows = "flake-parts";
    };
  };

  # VSCode
  nix-vscode-extensions = {
    url = "github:nix-community/nix-vscode-extensions";
    inputs.nixpkgs.follows = "nixpkgs-small";
  };

  vscode-server = {
    url = "github:nix-community/nixos-vscode-server";
    inputs.nixpkgs.follows = "nixpkgs-small";
  };
}