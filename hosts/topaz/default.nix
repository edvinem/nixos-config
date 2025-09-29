{ inputs, ... }:

[
  ./system.nix
  ./hardware.nix
  inputs.home-manager.nixosModules.home-manager
]
