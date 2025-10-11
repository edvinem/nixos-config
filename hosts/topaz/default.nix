{ inputs, ... }:
[
  # Hardware
  ./hardware.nix
  
  # Configuration
  ./system.nix
  
  # Home Manager
  inputs.home-manager.nixosModules.home-manager
  {
    home-manager.useGlobalPkgs = true;
    home-manager.useUserPackages = true;
  }
  
  # External modules
  inputs.lanzaboote.nixosModules.lanzaboote
  
  # Core modules
  ../../modules/core/core.nix
  ../../modules/core/bootloader.nix
  ../../modules/core/proxmox.nix
  ../../modules/core/auto-login.nix
  ../../modules/core/keyboard.nix
  ../../modules/core/sound.nix
  
  # Networking modules
  ../../modules/networking/mullvad.nix
  ../../modules/networking/ssh.nix
  
  # Security modules
  ../../modules/security/nftables.nix
  ../../modules/security/apparmor.nix
  
  # Package modules
  ../../modules/packages/sec-tools.nix
  ../../modules/packages/hax-tools.nix
]