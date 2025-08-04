{
  nix-gaming.url = "github:fufexan/nix-gaming";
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
      nil.follows = "nil";
      flake-utils.follows = "flake-utils";
      flake-parts.follows = "flake-parts";
    };
  };

  nix-vscode-extensions = {
    url = "github:nix-community/nix-vscode-extensions";
    inputs.nixpkgs.follows = "nixpkgs-small";
  };

  spicetify-nix = {
    url = "github:Gerg-L/spicetify-nix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  wallpkgs = {
    url = "github:NotAShelf/wallpkgs";
    inputs.nixpkgs.follows = "nixpkgs-small";
  };

  ags = {
    url = "github:Aylur/ags";
    inputs.nixpkgs.follows = "nixpkgs";
  };
}
