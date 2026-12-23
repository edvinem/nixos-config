{ config, pkgs, inputs, ... }: 

{
  ### ONYX ###
  # Main Desktop. UEFI
  # 3 Monitor Hyprland
  # Currently AMD

  ### SYSTEM ###
  networking.hostName = "onyx";
  system.stateVersion = "25.11";
  system.nixos.tags = [ "onyx-init" ];

  ### USER ###
  users.users.elliot = {
    isNormalUser = true;
    home = "/home/elliot";
    description = "";
    shell = pkgs.zsh;
    group = "elliot";
    extraGroups = [ "wheel" "networkmanager" ];
  };
  users.groups.elliot = {};

  ### MISC ###
  programs.zsh.enable = true;
  programs.dconf.enable = true;

  ### MODULES ###
  desktop.hyprland.enable = true;
  desktop.nvidia.enable = false;
  desktop.qol.enable = true;          # hyprlock PAM, fonts, nh, nix-ld, zram, mounts

  ### LOCAL AI ###  → http://127.0.0.1:8080 (Open WebUI), `oterm`, `ollama run <model>`
  ai.local = {
    enable = true;
    acceleration = "rocm";            # AMD GPU. Try "vulkan" if ROCm won't detect the card
    # rocmOverrideGfx = "11.0.0";     # only for cards ROCm doesn't list (see module docs)
    models = [
      "qwen3:8b"                      # general chat/coding, fits 8 GB VRAM
      "nomic-embed-text"              # embeddings for Open WebUI document chat (RAG)
    ];
  };

  system.core.enable = true;
  system.core.cpuGovernor = "schedutil";
  system.kernel.flavor = "latest";
  system.bootloader = {
    enable = true;
    type = "efi";
    loader = "systemd-boot";
    secureBoot = false;
    timeout = 0;
    enableEditor = true;
  };

  system.keyboard.enable = true;
  system.sound.enable = true;
  system.autoLogin.enable = true;
  system.loginMessage.enable = false;

  networking.mullvad.enable = true;
  networking.deluge.enable = true;
  networking.ssh.enable = false;
  networking.tailscale = {
    enable = true;
    useRoutingFeatures = "client";  # or "server", "both"
    authKeyFile = "/run/secrets/tailscale-auth";
    extraUpFlags = [ 
      "--accept-routes" 
      "--accept-dns=false" 
      "--ssh"
    ];
  };

  security.fail2ban.enable = false;
  security.firewall.enable = true;
  security.apparmor.enable = true;

  packages.packages.enable = true;
  packages.sec-tools.enable = true;
  packages.hax-tools.enable = true;
  packages.vm-tools.enable = false;
  packages.server-tools.enable = false;

  imports = [
    ../adef/modules.nix
    ../adef/inputs.nix
   ];

}
