{
  inputs = (import ./inputs/core.nix) //
           (import ./inputs/desktop.nix) //
           (import ./inputs/dev.nix) //
           (import ./inputs/security.nix) //
           (import ./inputs/overlays.nix);

  outputs = inputs:
    inputs.flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [ "x86_64-linux" "aarch64-linux" ];
      imports = [
        ./flake-parts/nixos.nix
        ./flake-parts/devshells.nix 
      ];
    };
}