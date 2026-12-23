{ config, lib, pkgs, osConfig ? { }, ... }:

# ── Waybar ────────────────────────────────────────────────────────────────────
# Desktop-oriented bar, coloured from the active stylix scheme. Started by
# systemd with the Hyprland session; restarted automatically on theme switch.
# Replaces dotfiles/waybar/* on this host (that one targets a laptop).

with lib;

let
  cfg = config.theme;
  c = config.lib.stylix.colors;
  ai = attrByPath [ "ai" "local" ] { enable = false; } osConfig;
  gateway = attrByPath [ "ai" "gateway" ] { enable = false; } osConfig;
  webui = "http://127.0.0.1:${toString (ai.webui.port or 8080)}";
  # Loaded-model query: llama-swap when the gateway is on, else Ollama
  aiName = if gateway.enable then "llama-swap" else "Ollama";
  aiQuery =
    if gateway.enable
    then "http://127.0.0.1:${toString gateway.port}/running"
    else "http://127.0.0.1:${toString (ai.ollamaPort or 11434)}/api/ps";
  aiFilter = if gateway.enable then ".running[0].model // empty" else ".models[0].name // empty";

  aiStatus = pkgs.writeShellApplication {
    name = "waybar-ai-status";
    runtimeInputs = with pkgs; [ curl jq ];
    text = ''
      if ! out=$(curl -sf --max-time 1 ${aiQuery}); then
        printf '%s\n' '{"text":"󰚩","class":"offline","tooltip":"${aiName} offline"}'
        exit 0
      fi
      model=$(printf '%s' "$out" | jq -r '${aiFilter}')
      if [ -n "$model" ]; then
        jq -cn --arg m "$model" '{text: ("󰚩 " + $m), class: "active", tooltip: ("Loaded: " + $m + "\nClick: Open WebUI · Right-click: oterm")}'
      else
        printf '%s\n' '{"text":"󰚩","class":"idle","tooltip":"${aiName} idle\nClick: Open WebUI · Right-click: oterm"}'
      fi
    '';
  };
in
{
  config = mkIf cfg.enable {
    # Shared dotfiles.nix also writes these paths; this host owns them now.
    home.file.".config/waybar/config".enable = mkForce false;
    home.file.".config/waybar/style.css".enable = mkForce false;

    programs.waybar = {
      enable = true;
      systemd.enable = true;

      settings.main = {
        layer = "top";
        position = "top";
        height = 34;
        margin-top = 6;
        margin-left = 10;
        margin-right = 10;
        spacing = 0;

        modules-left = [ "custom/launcher" "hyprland/workspaces" "mpris" ];
        modules-center = [ "clock" ];
        modules-right =
          optional ai.enable "custom/ai"
          ++ [ "cpu" "temperature" "memory" "pulseaudio" "network" "tray" "custom/theme" "custom/notification" "custom/power" ];

        "custom/launcher" = {
          format = "";
          tooltip-format = "Apps";
          on-click = "rofi -show drun";
          on-click-right = "wall pick";
        };

        "hyprland/workspaces" = {
          format = "{icon}";
          on-click = "activate";
          all-outputs = false;
          format-icons = {
            active = "";
            urgent = "";
            default = "";
          };
        };

        mpris = {
          format = "{player_icon} {title}";
          format-paused = "{status_icon} <i>{title}</i>";
          max-length = 40;
          player-icons = { default = "󰎈"; firefox = "󰈹"; spotify = "󰓇"; };
          status-icons = { paused = "󰏤"; };
        };

        clock = {
          format = "{:%H:%M}";
          format-alt = "{:%A %d %B  %H:%M}";
          tooltip-format = "<tt><small>{calendar}</small></tt>";
          calendar = {
            mode = "month";
            weeks-pos = "right";
            format = {
              months = "<span color='#${c.base0D}'><b>{}</b></span>";
              weeks = "<span color='#${c.base03}'>W{}</span>";
              weekdays = "<span color='#${c.base0A}'><b>{}</b></span>";
              today = "<span color='#${c.base08}'><b><u>{}</u></b></span>";
            };
          };
        };

        "custom/ai" = {
          exec = getExe aiStatus;
          return-type = "json";
          interval = 10;
          on-click = "xdg-open ${webui}";
          on-click-right = "kitty --class oterm -e oterm";
        };

        cpu = {
          format = " {usage}%";
          interval = 3;
          on-click = "kitty -e btop";
        };

        # AMD Ryzen package temperature (k10temp)
        temperature = {
          hwmon-path-abs = "/sys/devices/pci0000:00/0000:00:18.3/hwmon";
          input-filename = "temp1_input";
          critical-threshold = 85;
          format = " {temperatureC}°";
        };

        memory = {
          format = " {percentage}%";
          tooltip-format = "{used:0.1f} / {total:0.1f} GiB";
        };

        pulseaudio = {
          format = "{icon} {volume}%";
          format-muted = "󰝟";
          format-icons = { headphone = "󰋋"; default = [ "󰕿" "󰖀" "󰕾" ]; };
          scroll-step = 5;
          on-click = "hyprpwcenter";
          on-click-right = "swayosd-client --output-volume mute-toggle";
        };

        network = {
          format-ethernet = "󰈀";
          format-wifi = "󰤨 {essid}";
          format-disconnected = "󰤭";
          tooltip-format = "{ifname}  {ipaddr}\n󰁅 {bandwidthDownBytes}  󰁝 {bandwidthUpBytes}";
          interval = 5;
          on-click = "kitty -e nmtui";
        };

        tray = {
          icon-size = 16;
          spacing = 8;
        };

        "custom/theme" = {
          format = "󰏘";
          tooltip-format = "Switch theme";
          on-click = "theme";
          on-click-right = "wall pick";
        };

        "custom/notification" = {
          tooltip = false;
          format = "{icon}";
          format-icons = {
            notification = "󰂚<span foreground='#${c.base08}'><sup></sup></span>";
            none = "󰂚";
            dnd-notification = "󰂛<span foreground='#${c.base08}'><sup></sup></span>";
            dnd-none = "󰂛";
            inhibited-notification = "󰂚<span foreground='#${c.base08}'><sup></sup></span>";
            inhibited-none = "󰂚";
            dnd-inhibited-notification = "󰂛<span foreground='#${c.base08}'><sup></sup></span>";
            dnd-inhibited-none = "󰂛";
          };
          return-type = "json";
          exec = "swaync-client -swb";
          on-click = "swaync-client -t -sw";
          on-click-right = "swaync-client -d -sw";
          escape = true;
        };

        "custom/power" = {
          format = "⏻";
          tooltip-format = "Power";
          on-click = "powermenu";
        };
      };

      style = ''
        @define-color bg #${c.base00};
        @define-color bg-alt #${c.base01};
        @define-color sel #${c.base02};
        @define-color muted #${c.base03};
        @define-color dim #${c.base04};
        @define-color fg #${c.base05};
        @define-color red #${c.base08};
        @define-color orange #${c.base09};
        @define-color yellow #${c.base0A};
        @define-color green #${c.base0B};
        @define-color cyan #${c.base0C};
        @define-color accent #${c.base0D};
        @define-color accent2 #${c.base0E};

        * {
          font-family: "${config.stylix.fonts.monospace.name}", "${config.stylix.fonts.sansSerif.name}", sans-serif;
          font-size: 13px;
          min-height: 0;
          border: none;
          border-radius: 0;
        }

        window#waybar {
          background: transparent;
          color: @fg;
        }

        /* three floating glass islands */
        .modules-left, .modules-center, .modules-right {
          background: alpha(@bg, 0.72);
          border: 1px solid alpha(@accent, 0.30);
          border-radius: 14px;
          padding: 0 6px;
        }

        #custom-launcher {
          color: @accent;
          font-size: 17px;
          padding: 0 12px 0 8px;
        }

        #workspaces button {
          color: @dim;
          padding: 0 7px;
          margin: 5px 2px;
          border-radius: 10px;
          background: transparent;
          transition: all 200ms ease;
        }
        #workspaces button.active {
          color: @bg;
          padding: 0 14px;
          background: linear-gradient(90deg, @accent, @accent2);
        }
        #workspaces button.urgent { color: @bg; background: @red; }
        #workspaces button:hover { color: @fg; background: alpha(@accent, 0.20); box-shadow: none; }

        #mpris { color: @green; padding: 0 10px; }
        #mpris.paused { color: @muted; }

        #clock { color: @fg; font-weight: bold; padding: 0 14px; }

        #custom-ai, #cpu, #temperature, #memory, #pulseaudio, #network, #tray,
        #custom-theme, #custom-notification, #custom-power {
          padding: 0 9px;
        }
        #custom-ai.active  { color: @accent2; }
        #custom-ai.idle    { color: @dim; }
        #custom-ai.offline { color: @muted; }
        #cpu               { color: @cyan; }
        #temperature       { color: @yellow; }
        #temperature.critical { color: @red; }
        #memory            { color: @accent2; }
        #pulseaudio        { color: @green; }
        #pulseaudio.muted  { color: @muted; }
        #network           { color: @accent; }
        #network.disconnected { color: @red; }
        #custom-theme      { color: @accent2; }
        #custom-notification { color: @yellow; }
        #custom-power      { color: @red; padding-right: 12px; }

        #custom-ai:hover, #cpu:hover, #memory:hover, #pulseaudio:hover, #network:hover,
        #custom-theme:hover, #custom-notification:hover, #custom-power:hover, #custom-launcher:hover {
          background: alpha(@accent, 0.15);
          border-radius: 10px;
        }

        tooltip {
          background: alpha(@bg, 0.94);
          border: 1px solid alpha(@accent, 0.5);
          border-radius: 12px;
        }
        tooltip label { color: @fg; padding: 4px; }
      '';
    };
  };
}
