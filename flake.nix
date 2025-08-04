{
  inputs = (import ./flake-parts/inputs/core.nix)
    // (import ./flake-parts/inputs/hm.nix)
    // (import ./flake-parts/inputs/dev.nix)
    // (import ./flake-parts/inputs/gui.nix)
    // (import ./flake-parts/inputs/sec.nix)
    // (import ./flake-parts/inputs/hypr.nix)
    // (import ./flake-parts/inputs/overlays.nix);

  outputs = inputs @ { flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [ "x86_64-linux" "aarch64-linux" ];
      imports = [ ./flake-parts ];
    };
}
