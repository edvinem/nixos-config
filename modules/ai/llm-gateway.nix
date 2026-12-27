{ lib, config, pkgs, ... }:

# ── LLM gateway (the port of C:\AI) ───────────────────────────────────────────
#   dsh / apps → LiteLLM :4000 → llama-swap :9292 → llama.cpp, seppia or Strata (one at a time)
#                SearXNG :8085 (web search for dsh)
#
# llama-swap starts the model a request names and stops the previous one, which
# replaces run-*.bat and switch-model.bat. No Docker: the nftables forward chain
# in modules/security/firewall.nix drops container traffic.
#
# First run:
#   ai-secrets-import     # API keys from deploy-dsh.bat → ~/.config/ai (0600)
#   ai-models-fetch       # Qwen4 (~35 GB)
#   dsh-web

with lib;

let
  cfg = config.ai.gateway;
  swapUrl = "http://127.0.0.1:${toString cfg.port}";
  secretsDir = "${cfg.home}/.config/ai";

  llama = pkgs.llama-cpp.override { cudaSupport = true; };
  llamaServer = getExe' llama "llama-server";
  strata = pkgs.callPackage ./strata.nix { };
  seppia = pkgs.callPackage ./seppia.nix { };

  # `strata launch` etc. for use by hand. Its downloaded engine needs the NVIDIA driver's libraries.
  strataCli = pkgs.writeShellScriptBin "strata" ''
    export NIX_LD=/run/current-system/sw/share/nix-ld/lib/ld.so
    export NIX_LD_LIBRARY_PATH=/run/current-system/sw/share/nix-ld/lib:/run/opengl-driver/lib
    exec ${strata}/control/bin/strata "$@"
  '';

  qwen4Dir = "${cfg.modelDir}/qwen4-35b-a3b";
  dflashDir = "${cfg.modelDir}/qwen4-35b-a3b-dflash2";
  strataData = "${cfg.windowsAiDir}/Strata-data";
  uncensoredDir = "${cfg.windowsAiDir}/models/qwen-uncensored";

  # Same tuning as strata-iq2_xs.json on Windows, plus the VRAM reserve its log asked for
  # ("only 31 MiB of VRAM free ... Add --vram-reserve-mib 1728").
  strataConfig = quant: extraArgs: pkgs.writeText "strata-${toLower quant}.json" (builtins.toJSON {
    exe = "${strata}/engine/strata";
    args = [
      "--pack" "${strataData}/packs/${toLower quant}"
      "--native" "${strataData}/models/${quant}/Qwen3.8-Flash-Next-GSQ-RCO-${quant}-00001-of-00002.gguf"
      "--ple-gguf" "${strataData}/models/${quant}/Qwen3.8-Flash-Next-GSQ-RCO-${quant}-00002-of-00002.gguf"
      "--expert-profile" "${strata}/control/data/expert-profile.bin"
      "--expert-cache" "auto"
      "--prefill" "auto"
      "--spec" "4"
      "--spec-min-p" "0.5"
      "--mtp" "${strataData}/mtp/rt"
      "--max-context" "131072"
      "--kv" "int8"
      "--vram-reserve-mib" "1728"
    ] ++ extraArgs;
    cwd = "/var/cache/llama-swap";
    tokenizer = "${strataData}/packs/${toLower quant}/tokenizer";
    model_name = "qwen3.8-flash-next-${toLower quant}";
    fit_max_tokens = true;
    reasoning_budget_tokens = 2048;
    sampling = { temperature = 0.6; top_p = 0.95; top_k = 20; min_p = 0.0; };
    env.STRATA_PF_FUSED = "1";
    log = "/var/cache/llama-swap/strata-${toLower quant}.log";
    lib_dirs = [ "/run/opengl-driver/lib" ];
    gpu = 0;
    gpus_asked = true;
  });

  strataModel = quant: extraArgs: {
    cmd = concatStringsSep " " [
      "${strata}/control/python/bin/python3 -B ${strata}/control/serve/server.py"
      "--engine strata --any-model --config ${strataConfig quant extraArgs}"
      "--host 127.0.0.1 --port \${PORT}"
    ];
    checkEndpoint = "/health";
    ttl = cfg.idleUnloadSeconds;
    env = [
      "HOME=/var/cache/llama-swap"
      "NIX_LD=/run/current-system/sw/share/nix-ld/lib/ld.so"
      "NIX_LD_LIBRARY_PATH=/run/current-system/sw/share/nix-ld/lib:/run/opengl-driver/lib"
    ];
  };

  models = {
    # Default. Fits the 3090, so the slow SATA disk only matters while loading.
    "qwen4-35b-a3b" = {
      cmd = concatStringsSep " " [
        "${llamaServer} --host 127.0.0.1 --port \${PORT}"
        "-m ${qwen4Dir}/Qwen4-35B-A3B-UD-IQ4_XS-00001-of-00002.gguf"
        "-md ${qwen4Dir}/mtp-Qwen4-35B-A3B-Q4_K.gguf --spec-type draft-mtp --spec-draft-n-max 3"
        "--mmproj ${qwen4Dir}/mmproj-BF16.gguf --no-mmproj-offload"
        "-c ${toString cfg.qwen4Context} -np 1 -ctk q8_0 -ctv q8_0 -b 2048 -ub 1024"
        # Leaves room for the desktop. Moves experts to the CPU if the card is too full.
        "--fit on --fit-target ${toString cfg.vramReserveMiB}"
        # Keep the 11.5 GB n-gram table in RAM: random reads from a spinning disk are far too slow.
        "--lazy-mode off"
        "--jinja --temp 1.0 --top-p 0.95 --top-k 20 --min-p 0.0"
      ];
      ttl = cfg.idleUnloadSeconds;
    };
  } // optionalAttrs cfg.seppia.enable {
    # The same Qwen4 file on another engine: much more context, but beta software.
    "qwen4-35b-a3b-seppia" = {
      cmd = concatStringsSep " " [
        "${getExe seppia} serve ${qwen4Dir}/Qwen4-35B-A3B-UD-IQ4_XS-00001-of-00002.gguf"
        "--host 127.0.0.1 --port \${PORT} --model-id qwen4-35b-a3b-seppia"
        "--drafter dflash2 --drafter-path ${dflashDir}"
        "--quant kv=${cfg.seppia.kv} --ctx ${toString cfg.seppia.context} --max-batch 1"
        "--embed-host on --vram-reserve ${toString cfg.vramReserveMiB}M --no-vision"
        "--temperature 1.0 --top-p 0.95 --top-k 20 --no-banner"
      ];
      checkEndpoint = "/ready";
      ttl = cfg.idleUnloadSeconds;
      env = [ "HOME=/var/cache/llama-swap" ];
    };
  } // optionalAttrs cfg.windowsModels.enable {
    "qwen3.8-flash-next-iq2_xs" = strataModel "IQ2_XS" [ "--kv-resident" "65536" "--prompt-cache-tail" ];
    "qwen3.8-flash-next-iq3_xxs" = strataModel "IQ3_XXS" [ ];

    # run-uncensored.bat
    "qwen3.8-flash-next-uncensored" = {
      cmd = concatStringsSep " " [
        "${llamaServer} --host 127.0.0.1 --port \${PORT}"
        "-m ${uncensoredDir}/Qwen3.8-Flash-Next-Uncensored-IQ2_XXS-00001-of-00002.gguf"
        "--mmproj ${uncensoredDir}/mmproj-Qwen3.8-Flash-Next-Uncensored-F16.gguf --no-mmproj-offload"
        "-c 32768 -np 1 -ctk q8_0 -ctv q8_0"
        # Replaces the hand-tuned -ngl 99 --n-cpu-moe 20
        "--fit on --fit-target ${toString cfg.vramReserveMiB}"
        "--jinja --temp 1.0 --top-p 0.95 --top-k 20 --min-p 0.0"
      ];
      ttl = cfg.idleUnloadSeconds;
    };
  };

  # name shown to clients → llama-swap id and limits (names kept from litellm/config.yaml)
  published = {
    "Qwen4-35B-A3B" = { id = "qwen4-35b-a3b"; ctx = cfg.qwen4Context; out = 16384; };
  } // optionalAttrs cfg.seppia.enable {
    "Qwen4-35B-A3B-seppia" = { id = "qwen4-35b-a3b-seppia"; ctx = cfg.seppia.context; out = 16384; };
  } // optionalAttrs cfg.windowsModels.enable {
    "Qwen3.8-Flash-Next-IQ2_XS" = { id = "qwen3.8-flash-next-iq2_xs"; ctx = 131072; out = 16384; };
    "Qwen3.8-Flash-Next-IQ3_XXS" = { id = "qwen3.8-flash-next-iq3_xxs"; ctx = 131072; out = 16384; };
    "Qwen3.8-Flash-Next-uncensored" = { id = "qwen3.8-flash-next-uncensored"; ctx = 32768; out = 4096; };
  };

  secretsImport = pkgs.writeShellApplication {
    name = "ai-secrets-import";
    runtimeInputs = with pkgs; [ coreutils gnused gnugrep openssl ];
    text = ''
      # deploy-dsh.bat → ~/.config/ai/{dsh,gateway,searx}.env. Never prints a value.
      bat=''${1:-$HOME/AI/deploy-dsh.bat}
      dir=${secretsDir}
      [ -r "$bat" ] || { echo "cannot read $bat" >&2; exit 1; }
      umask 077
      mkdir -p "$dir"
      if [ -e "$dir/dsh.env" ]; then
        echo "$dir/dsh.env already exists; move it away to import again" >&2
        exit 1
      fi
      tmp=$(mktemp "$dir/.import.XXXXXX")
      trap 'rm -f "$tmp"' EXIT
      # Only credentials. Values are single-quoted for both sh and systemd.
      tr -d '\r' < "$bat" \
        | sed -nE 's/^set "([A-Z_]*(KEY|SECRET|TOKEN|PASSWORD))=(.*)"$/\1\t\3/p' \
        | while IFS=$'\t' read -r name value; do
            case $value in
              *"'"*) echo "skipped $name: contains a single quote, add it by hand" >&2 ;;
              *) printf "%s='%s'\n" "$name" "$value" ;;
            esac
          done > "$tmp"
      grep -q '^LITELLM_API_KEY=' "$tmp" || { echo "no LITELLM_API_KEY in $bat" >&2; exit 1; }
      # LiteLLM only gets the one key it needs, not the homelab credentials.
      sed -n 's/^LITELLM_API_KEY=/LITELLM_MASTER_KEY=/p' "$tmp" > "$dir/gateway.env"
      printf "SEARX_SECRET_KEY='%s'\n" "$(openssl rand -hex 32)" > "$dir/searx.env"
      mv "$tmp" "$dir/dsh.env"
      echo "wrote $dir/{dsh,gateway,searx}.env:"
      cut -d= -f1 "$dir/dsh.env" | sed 's/^/  /'
    '';
  };

  modelsFetch = pkgs.writeShellApplication {
    name = "ai-models-fetch";
    runtimeInputs = with pkgs; [ coreutils curl ];
    text = ''
      # Resumable and checked against pinned SHA-256 sums.
      repo=https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF/resolve/main
      mkdir -p ${qwen4Dir}
      cd ${qwen4Dir}
      get() {
        local out sum
        out=$(basename "$1")
        sum=$2
        if [ -e "$out" ]; then echo "have $out"; return; fi
        echo "fetching $out"
        curl -fL --retry 5 -C - -o "$out.part" "$repo/$1"
        echo "$sum  $out.part" | sha256sum -c --quiet || { echo "bad checksum: $PWD/$out.part" >&2; exit 1; }
        mv "$out.part" "$out"
      }
      get MTP/mtp-Qwen4-35B-A3B-Q4_K.gguf 7f8c0bb48b83d2cb25bc97d1106c6d751a8be588ef8dd4a109b18b15e86e33aa
      get mmproj-BF16.gguf db3ccef727493272bd338ca87a3e186caaf5fe442118de1c561f7e07ac15a70e
      get UD-IQ4_XS/Qwen4-35B-A3B-UD-IQ4_XS-00001-of-00002.gguf 9ac1d6d207656af457571f7acd06896f0af1a71c40cd14ea1c99d2c1d2bd1832
      get UD-IQ4_XS/Qwen4-35B-A3B-UD-IQ4_XS-00002-of-00002.gguf 419b93856e79a6f2338160d98d3b6b75042c57786af92c3010405b7b808dc4b4
    '' + optionalString cfg.seppia.enable ''
      # Drafter for seppia, 0.8 GB
      repo=https://huggingface.co/RadixArk/Qwen4-35B-A3B-Dflash2/resolve/162f0a55c9d0649a91eaf7d4514df15f6c5c95c8
      mkdir -p ${dflashDir}
      cd ${dflashDir}
      get config.json 62812584d0cb5a1824a8141d7996cd546a97df952fe785a8e6e0c07e96a0801f
      get model.safetensors 50dd263ecee4e8e8ec26c1a7c3d3b9630450305483c35cad2f4b60cb7ad3dc9d
    '' + ''
      echo "done: ${cfg.modelDir}"
    '';
  };

  # dsh needs the official Node build: its node-addon-require-builtin inspects Node's machine
  # code and stops with "Unsupported/no-getter" on the one from nixpkgs.
  nodeOfficial = pkgs.stdenv.mkDerivation rec {
    pname = "nodejs-official";
    version = "24.22.3";
    src = pkgs.fetchurl {
      url = "https://nodejs.org/dist/v${version}/node-v${version}-linux-x64.tar.xz";
      sha256 = "4f2b175a6d53a5c617a80dba2676238a0688cef28c6da4eba35c7d844e66fcfb";
    };
    nativeBuildInputs = [ pkgs.autoPatchelfHook ];
    buildInputs = [ pkgs.stdenv.cc.cc.lib ];
    dontConfigure = true;
    dontBuild = true;
    dontStrip = true;
    installPhase = ''
      mkdir -p $out
      cp -r bin lib $out/
    '';
  };

  dshWeb = pkgs.writeShellApplication {
    name = "dsh-web";
    runtimeInputs = [ nodeOfficial ] ++ (with pkgs; [ uv curl openssh ]);
    text = ''
      # deploy-dsh.bat. Extra arguments go to `dsh web`.
      env_file=${secretsDir}/dsh.env
      [ -r "$env_file" ] || { echo "run ai-secrets-import first" >&2; exit 1; }
      set -a
      # shellcheck disable=SC1090
      . "$env_file"
      set +a

      check() {
        if curl -sf -o /dev/null -m 10 "''${@:2}"; then echo "[ OK ] $1"; else echo "[WARN] $1 not ready"; fi
      }
      check SearXNG "http://127.0.0.1:8085/search?q=test&format=json"
      check llama-swap ${swapUrl}/v1/models
      check LiteLLM http://127.0.0.1:4000/health/liveliness
      exec npx -y @deepseek-ai/dsh@${cfg.dshVersion} web "$@"
    '';
  };
in
{
  options.ai.gateway = {
    enable = mkEnableOption "local LLM gateway (llama-swap + LiteLLM + SearXNG + dsh)";

    port = mkOption {
      type = types.port;
      default = 9292;
      description = "llama-swap port (OpenAI-compatible, localhost only, no key).";
    };

    home = mkOption {
      type = types.str;
      default = "/home/elliot";
      description = "Home of the user who runs dsh. Holds .config/ai/*.env.";
    };

    user = mkOption {
      type = types.str;
      default = "elliot";
      description = "Owner of modelDir.";
    };

    modelDir = mkOption {
      type = types.str;
      default = "/srv/ai/models";
      description = "Where ai-models-fetch puts new models.";
    };

    qwen4Context = mkOption {
      type = types.int;
      default = 262144;
      description = ''
        Context for Qwen4 on llama.cpp (native limit 1048576). It takes about 1.3 GiB of VRAM
        per 128K; what no longer fits moves to the CPU, which is slower. dsh has its own copy
        of this number: contextWindow in ~/.dsh/profiles/web/cordis.patch.yml.
      '';
    };

    seppia = {
      enable = mkEnableOption "Qwen4 on the seppia engine as an extra model (beta, BUSL-1.1)";
      context = mkOption {
        type = types.int;
        default = 524288;
        description = "Context for Qwen4 on seppia. Keep contextWindow in dsh's cordis.patch.yml the same.";
      };
      kv = mkOption {
        type = types.enum [ "int8" "seal4" "seal42" "seal3" "seal2" ];
        default = "seal2";
        description = "KV cache format. seal2 is the smallest; int8 is more exact but needs far more VRAM.";
      };
    };

    vramReserveMiB = mkOption {
      type = types.int;
      default = 1536;
      description = "VRAM llama.cpp and seppia leave free. Can be ~512 when no monitor hangs on the NVIDIA card.";
    };

    idleUnloadSeconds = mkOption {
      type = types.int;
      default = 1800;
      description = "Unload an idle model after this long, to free VRAM (e.g. for games).";
    };

    dshVersion = mkOption {
      type = types.str;
      default = "0.2.0-rc.2";
    };

    cudaCapabilities = mkOption {
      type = types.listOf types.str;
      default = [ "8.6" ];
      description = "GPU architectures to compile for. 8.6 is RTX 30. Fewer means a faster build.";
    };

    windowsModels = {
      enable = mkEnableOption "the Flash-Next models on the Windows NVMe partition, mounted read-only";
      uuid = mkOption {
        type = types.str;
        example = "E064355364352DA2";
        description = "UUID of the NTFS partition.";
      };
    };

    windowsAiDir = mkOption {
      type = types.str;
      default = "/srv/windows/AI";
      description = ''
        The AI folder on the NVMe. Flash-Next reads its 29 GB n-gram table at random while
        it answers, so it should not be served from the copy on the SATA hard disk.
      '';
    };
  };

  config = mkIf cfg.enable {
    assertions = [
      {
        assertion = config.programs.nix-ld.enable;
        message = "ai.gateway runs Strata's prebuilt binaries and needs programs.nix-ld.enable.";
      }
    ];

    nixpkgs.config.cudaCapabilities = cfg.cudaCapabilities;

    environment.systemPackages = [
      llama
      dshWeb
      modelsFetch
      secretsImport
      strataCli
      pkgs.nvtop
    ] ++ optional cfg.seppia.enable seppia;

    systemd.tmpfiles.rules = [
      "d /srv/ai 0755 ${cfg.user} users -"
      "d ${cfg.modelDir} 0755 ${cfg.user} users -"
    ];

    fileSystems."/srv/windows" = mkIf cfg.windowsModels.enable {
      device = "/dev/disk/by-uuid/${cfg.windowsModels.uuid}";
      fsType = "ntfs3";
      options = [ "ro" "nofail" "noatime" "umask=022" "x-systemd.device-timeout=10s" ];
    };

    services.llama-swap = {
      enable = true;
      listenAddress = "0.0.0.0"; # exposed to AI control plane (VLAN 200); revert to 127.0.0.1 when dedicated AI server lands
      port = cfg.port;
      settings = {
        healthCheckTimeout = 900; # first load from a hard disk takes minutes
        startPort = 9300;
        inherit models;
      };
    };
    systemd.services.llama-swap = {
      after = optional cfg.windowsModels.enable "srv-windows.mount";
      serviceConfig = {
        LimitMEMLOCK = "infinity"; # Strata pins ~35 GB for the GPU
        MemoryDenyWriteExecute = mkForce false; # CUDA kernels compiled at load time
        TimeoutStopSec = 60; # releasing pinned memory is slow
      };
    };

    services.litellm = {
      enable = true;
      host = "127.0.0.1";
      port = 4000;
      environmentFile = "${secretsDir}/gateway.env";
      settings = {
        model_list = mapAttrsToList (name: m: {
          model_name = name;
          litellm_params = {
            model = "openai/${m.id}";
            api_base = "${swapUrl}/v1";
            api_key = "none";
            timeout = 3600;
            stream_timeout = 3600;
            max_retries = 0;
            allowed_openai_params = [ "reasoning_effort" ];
          };
          model_info = {
            max_input_tokens = m.ctx;
            max_output_tokens = m.out;
            supports_function_calling = true;
            supports_reasoning = true;
          };
        }) published;
        litellm_settings.drop_params = true;
        general_settings.master_key = "os.environ/LITELLM_MASTER_KEY";
      };
    };
    # Without this file the unit would fail in a loop until ai-secrets-import has run.
    systemd.services.litellm.unitConfig.ConditionPathExists = "${secretsDir}/gateway.env";

    services.searx = {
      enable = true;
      package = pkgs.searxng;
      environmentFile = "${secretsDir}/searx.env";
      settings = {
        use_default_settings = true;
        server = {
          bind_address = "127.0.0.1";
          port = 8085;
          secret_key = "$SEARX_SECRET_KEY";
          limiter = false;
          image_proxy = false;
          method = "GET";
        };
        search = {
          formats = [ "html" "json" ];
          safe_search = 0;
          autocomplete = "";
        };
        outgoing = {
          request_timeout = 6.0;
          max_request_timeout = 12.0;
        };
        engines = [
          { name = "ahmia"; disabled = true; }
          { name = "torch"; disabled = true; }
          { name = "stackoverflow"; disabled = false; }
          { name = "github"; disabled = false; }
          { name = "mojeek"; disabled = false; }
        ];
      };
    };
    systemd.services.searx.unitConfig.ConditionPathExists = "${secretsDir}/searx.env";
    systemd.services.searx-init.unitConfig.ConditionPathExists = "${secretsDir}/searx.env";
  };
}
