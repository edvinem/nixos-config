{
  # Only declare core inputs that flake-parts needs
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
  };

  outputs = inputs:
    inputs.flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [ "x86_64-linux" "aarch64-linux" ];
      imports = [
        ./flake-parts/inputs.nix      # Import inputs first
        ./flake-parts/nixos.nix
        ./flake-parts/devshells.nix 
      ];
    };
}