{ inputs, ... }:
{
  imports = [
    # Core
    ../../modules/core/core.nix
    ../../modules/core/bootloader.nix
    ../../modules/core/proxmox.nix
    ../../modules/core/auto-login.nix
    ../../modules/core/keyboard.nix
    ../../modules/core/sound.nix
    
    # Networking
    ../../modules/networking/mullvad.nix
    ../../modules/networking/ssh.nix
    ../../modules/networking/deluge.nix
    
    # Security
    ../../modules/security/nftables.nix
    ../../modules/security/apparmor.nix
    ../../modules/security/fail2ban.nix

    # Packages
    ../../modules/packages/sec-tools.nix
    ../../modules/packages/hax-tools.nix
    ../../modules/packages/packages.nix
  ];
}