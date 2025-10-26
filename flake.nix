{
  inputs = {
    inputs = import ./flake-parts/inputs.nix; 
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