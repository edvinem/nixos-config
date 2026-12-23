{ lib, config, pkgs, ... }:

# ── Local AI stack ────────────────────────────────────────────────────────────
#   Ollama (LLM runtime, GPU accelerated)   →  http://127.0.0.1:11434
#   Open WebUI (ChatGPT-style frontend)     →  http://127.0.0.1:8080
#   oterm (terminal chat client)            →  `oterm`
#
# Minimal host usage:
#   ai.local.enable = true;
#   ai.local.acceleration = "rocm";   # rocm | vulkan | cuda | cpu
#
# Models in `ai.local.models` are pulled automatically after boot
# (needs network). Add more anytime: `ollama pull <model>`.

with lib;

let
  cfg = config.ai.local;

  ollamaPackage = {
    rocm = pkgs.ollama-rocm;
    vulkan = pkgs.ollama-vulkan;
    cuda = pkgs.ollama-cuda;
    cpu = pkgs.ollama;
  }.${cfg.acceleration};

  isLocalOnly = cfg.listenAddress == "127.0.0.1" || cfg.listenAddress == "::1";
in
{
  options.ai.local = {
    enable = mkEnableOption "local AI stack (Ollama + Open WebUI + CLI clients)";

    acceleration = mkOption {
      type = types.enum [ "rocm" "vulkan" "cuda" "cpu" ];
      default = "cpu";
      description = ''
        GPU backend for Ollama.
          - "rocm"   AMD GPUs (RDNA2+ officially; older/unsupported cards: set rocmOverrideGfx)
          - "vulkan" any GPU with a Vulkan driver (fallback if ROCm doesn't like your card)
          - "cuda"   NVIDIA GPUs
          - "cpu"    no GPU
      '';
    };

    rocmOverrideGfx = mkOption {
      type = types.nullOr types.str;
      default = null;
      example = "11.0.0";
      description = ''
        HSA_OVERRIDE_GFX_VERSION for AMD cards ROCm doesn't officially list.
        Common values: "10.3.0" (RDNA2, e.g. RX 6700), "11.0.0" (RDNA3, e.g. RX 7600).
        Check your card with: `nix shell nixpkgs#rocmPackages.rocminfo -c rocminfo | grep gfx`
      '';
    };

    models = mkOption {
      type = types.listOf types.str;
      default = [ ];
      example = [ "qwen3:8b" "nomic-embed-text" ];
      description = "Models pulled automatically once Ollama has started.";
    };

    listenAddress = mkOption {
      type = types.str;
      default = "127.0.0.1";
      description = ''
        Address Ollama and Open WebUI bind to. Keep 127.0.0.1 for local-only.
        Anything else turns Open WebUI login on (the nftables firewall still
        has to allow the ports, e.g. via security.firewall.trustedInterfaces = [ "tailscale0" ]).
      '';
    };

    ollamaPort = mkOption {
      type = types.port;
      default = 11434;
    };

    openaiBaseUrl = mkOption {
      type = types.nullOr types.str;
      default = null;
      example = "http://127.0.0.1:9292/v1";
      description = "OpenAI-compatible server whose models Open WebUI also offers (e.g. ai.gateway).";
    };

    webui = {
      enable = mkOption {
        type = types.bool;
        default = true;
        description = "Run Open WebUI as a browser frontend for Ollama.";
      };
      port = mkOption {
        type = types.port;
        default = 8080;
      };
    };

    extraPackages = mkOption {
      type = types.listOf types.package;
      default = [ ];
      description = "Extra AI tooling to install system-wide.";
    };
  };

  config = mkIf cfg.enable {
    hardware.graphics.enable = mkIf (cfg.acceleration != "cpu") true;

    services.ollama = {
      enable = true;
      package = ollamaPackage;
      host = cfg.listenAddress;
      port = cfg.ollamaPort;
      loadModels = cfg.models;
      rocmOverrideGfx = mkIf (cfg.acceleration == "rocm" && cfg.rocmOverrideGfx != null) cfg.rocmOverrideGfx;
      environmentVariables = {
        OLLAMA_FLASH_ATTENTION = "1";   # faster + less VRAM on supported backends
        OLLAMA_KV_CACHE_TYPE = "q8_0";  # ~half the KV-cache memory, negligible quality loss
        OLLAMA_KEEP_ALIVE = "30m";      # keep the last model warm for a while
        OLLAMA_MAX_LOADED_MODELS = "2";
      };
    };

    services.open-webui = mkIf cfg.webui.enable {
      enable = true;
      host = cfg.listenAddress;
      port = cfg.webui.port;
      environment = {
        OLLAMA_BASE_URL = "http://127.0.0.1:${toString cfg.ollamaPort}";
        WEBUI_AUTH = if isLocalOnly then "False" else "True";
        ENABLE_OPENAI_API = if cfg.openaiBaseUrl != null then "True" else "False";
        ANONYMIZED_TELEMETRY = "False";
        DO_NOT_TRACK = "True";
        SCARF_NO_ANALYTICS = "True";
      } // optionalAttrs (cfg.openaiBaseUrl != null) {
        OPENAI_API_BASE_URL = cfg.openaiBaseUrl;
        OPENAI_API_KEY = "none";
      };
    };

    environment.systemPackages =
      [ pkgs.oterm ]
      ++ optional (cfg.acceleration == "rocm") pkgs.amdgpu_top
      ++ optional (cfg.acceleration == "cuda") pkgs.nvtopPackages.nvidia
      ++ cfg.extraPackages;

    # `ollama` CLI talks to the service without extra flags
    environment.sessionVariables.OLLAMA_HOST = "http://127.0.0.1:${toString cfg.ollamaPort}";
  };
}
