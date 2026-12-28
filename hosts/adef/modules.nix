{ inputs, ... }:
{
  imports = [
    # Desktop
    ../../modules/desktop/hyprland.nix
    ../../modules/desktop/nvidia.nix
    ../../modules/desktop/gnome.nix
    ../../modules/desktop/qol.nix

    # AI
    ../../modules/ai/local-ai.nix
    ../../modules/ai/llm-gateway.nix

    # System
    ../../modules/system/core.nix
    ../../modules/system/bootloader.nix
    ../../modules/system/auto-login.nix
    ../../modules/system/keyboard.nix
    ../../modules/system/sound.nix
    ../../modules/system/login-message.nix
    
    # Networking
    ../../modules/networking/mullvad.nix
    ../../modules/networking/ssh.nix
    ../../modules/networking/deluge.nix
    ../../modules/networking/tailscale.nix
    ../../modules/networking/truenas.nix
    ../../modules/networking/wifi-ap.nix
    
    # Security
    ../../modules/security/firewall.nix
    ../../modules/security/apparmor.nix
    ../../modules/security/fail2ban.nix

    # Packages
    ../../modules/packages/packages.nix
    ../../modules/packages/sec-tools.nix
    ../../modules/packages/hax-tools.nix
    ../../modules/packages/vm-tools.nix
    ../../modules/packages/server-tools.nix
    ../../modules/packages/nixpkgs-workarounds.nix
  ];
}
