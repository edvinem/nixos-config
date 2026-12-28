{ config, pkgs, inputs, ... }: 

{
  ### ONYX ###
  # Main Desktop. UEFI
  # 3 Monitor Hyprland
  # AMD CPU (iGPU unused) + NVIDIA RTX 3090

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
  desktop.nvidia.enable = true;       # RTX 3090, open kernel modules
  desktop.qol.enable = true;          # hyprlock PAM, fonts, nh, nix-ld, zram, mounts

  ### LOCAL AI ###
  # The 3090 belongs to the gateway: llama-swap runs one big model at a time.
  # First run: ai-secrets-import, ai-models-fetch, dsh-web (see README.md)
  ai.gateway = {
    enable = true;
    seppia.enable = true;             # Qwen4 with 512K context, beta engine
    windowsModels = {                 # Flash-Next, read-only from the Windows NVMe
      enable = true;
      uuid = "E064355364352DA2";
    };
  };

  # Open WebUI (http://127.0.0.1:8080) as a front end for the gateway.
  # Ollama stays on the CPU, for embeddings only, so it never takes VRAM.
  ai.local = {
    enable = true;
    acceleration = "cpu";
    openaiBaseUrl = "http://127.0.0.1:9292/v1";
    models = [ "nomic-embed-text" ];  # embeddings for Open WebUI document chat (RAG)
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
  networking.truenas = {              # /mnt/nas/<share>, mounted on first use
    enable = true;
    host = "10.10.100.100";
    shares = {
      media = "rw";
      pictures = "ro";                # Immich library: change it through Immich
      resources = "ro";               # scripts that the containers run
      # Left out on purpose: appdata (live container data) and backups
    };
  };
  networking.tailscale = {
    enable = false;
    useRoutingFeatures = "client";  # or "server", "both"
    authKeyFile = "/run/secrets/tailscale-auth";
    extraUpFlags = [ 
      "--accept-routes" 
      "--accept-dns=false" 
      "--ssh"
    ];
  };

  # Workaround: nixpkgs pythonMetadataCheckPhase fails for deluge-gtk 2.2.0
  # (upstream dist-info name is "deluge", derivation pname is "deluge-gtk").
  # Drop once upstream fixes the package.
  nixpkgs.overlays = [
    (final: prev: {
      deluge-gtk = prev.deluge-gtk.overridePythonAttrs (_: {
        dontCheckPythonMetadata = true;
      });
      # opentelemetry-instrumentation-* 0.64b0 test suites fail against
      # current deps (e.g. sqlalchemy comment-injection assertions). The
      # instrumentation is fine for tracing; skip the broken test suites
      # across the whole family.
      python3Packages = prev.python3Packages.overrideScope (
        self: super:
          (pkgs.lib.mapAttrs (name: pkg:
            if pkgs.lib.hasPrefix "opentelemetry-instrumentation-" name
               && pkg ? overridePythonAttrs
            then pkg.overridePythonAttrs (_: { doCheck = false; dontCheckRuntimeDeps = true;
              pythonImportsCheck = [ ];
            })
            else pkg
          ) super)
          // {
          # podman 5.8.0 python bindings: 5 unit tests fail on API URL-format
          # assertions against current deps; runtime behaviour is fine.
          podman = super.podman.overridePythonAttrs (_: {
            doCheck = false;
          });
          # pydantic-ai-harness 2.54.0 pins pydantic-ai-slim==2.54.0 but
          # nixpkgs ships 2.79.0; the runtime-deps check fails on the pin.
          pydantic-ai-harness = super.pydantic-ai-harness.overridePythonAttrs (_: {
            dontCheckRuntimeDeps = true;
          });
        }
      );
    })
  ];

  security.fail2ban.enable = false;
  security.firewall.enable = true;
  # llama-swap (OpenAI-compatible model router) for the AI control plane on VLAN 200.
  # Router-side rules limit which VLANs can reach it; see homelab-ai PHASE5 proposal.
  security.firewall.allowedInputTCPPorts = [ 9292 ];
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
