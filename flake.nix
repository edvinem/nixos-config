{
  inputs = let
    core = import ./inputs/core.nix;
    desktop = import ./inputs/desktop.nix;
    dev = import ./inputs/dev.nix;
    security = import ./inputs/security.nix;
    overlays = import ./inputs/overlays.nix;
  in
    core // desktop // dev // security // overlays;

  outputs = inputs:
    inputs.flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [ "x86_64-linux" "aarch64-linux" ];
      imports = [
        ./flake-parts/nixos.nix
        ./flake-parts/devshells.nix 
      ];
    };
}