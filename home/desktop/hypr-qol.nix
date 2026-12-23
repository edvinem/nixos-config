{ config, options, lib, pkgs, osConfig ? { }, ... }:

# ── Hyprland quality-of-life (user side) ──────────────────────────────────────
# Layered ON TOP of the shared dotfiles/hypr/hyprland.lua. This module writes
# ~/.config/hypr/hyprland.lua = shared config + monitorConfig + the QoL layer.
#
# Cheat sheet (all new, no existing bind changed):
#   SUPER W / SUPER SHIFT W   wallpaper picker / random wallpaper
#   SUPER L                   lock screen
#   SUPER SHIFT V             clipboard history
#   SUPER .                   emoji picker
#   SUPER SHIFT C             colour picker (copies hex)
#   SUPER N                   notification centre
#   SUPER SHIFT N             night light toggle
#   SUPER T                   toggle floating
#   SUPER Z / SUPER SHIFT Z   scratchpad toggle / send window to scratchpad
#   Print / SHIFT Print       region / full screenshot (→ file + clipboard)
#   SUPER Print               region screenshot → annotate in satty
#   SUPER SHIFT R             start/stop screen recording (region)
#   SUPER A / SUPER SHIFT A   local AI: terminal chat / Open WebUI   (if ai.local is on)
#   SUPER SHIFT T             theme picker                          (if home/theme is on)
#   SUPER Escape              power menu                            (if home/theme is on)
#   media + volume keys       with on-screen display

with lib;

let
  cfg = config.desktop.hyprQol;
  c = config.lib.stylix.colors;
  monoFont = config.stylix.fonts.monospace.name;

  ai = attrByPath [ "ai" "local" ] { enable = false; } osConfig;
  themed = config.theme.enable or false; # home/theme imported + enabled

  blurVariants = {
    kawase = 0; frost = 1; ripple = 2; drops = 3; water = 4; fluid_jar = 5;
    prism = 6; heat_shimmer = 7; acrylic = 8; aurora = 9; haze = 10;
  };

  # ── Scripts ────────────────────────────────────────────────────────────────
  wall = pkgs.writeShellApplication {
    name = "wall";
    runtimeInputs = with pkgs; [ awww imagemagick coreutils findutils gnugrep util-linux config.programs.rofi.package ];
    text = ''
      WALLDIR="''${WALLDIR:-${cfg.wallpaperDir}}"
      STATE="''${XDG_CACHE_HOME:-$HOME/.cache}/wall"
      THUMBS="$STATE/thumbs"
      THEME='window { width: 72%; } listview { columns: 5; lines: 3; spacing: 12px; } element { orientation: vertical; padding: 8px; border-radius: 12px; } element-icon { size: 200px; } element-text { horizontal-align: 0.5; }'
      transitions=(grow outer wave wipe center)
      mkdir -p "$THUMBS"

      list() {
        find -L "$WALLDIR" -maxdepth 1 -type f \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.webp' -o -iname '*.gif' \) | sort
      }

      ensure_daemon() {
        awww query >/dev/null 2>&1 && return 0
        setsid -f awww-daemon >/dev/null 2>&1
        for _ in $(seq 1 50); do
          awww query >/dev/null 2>&1 && return 0
          sleep 0.1
        done
        echo "wall: awww-daemon did not start" >&2
        return 1
      }

      apply() {
        local img="$1" t
        if [ ! -f "$img" ]; then
          echo "wall: no such file: $img" >&2
          return 1
        fi
        ensure_daemon
        t="''${transitions[RANDOM % ''${#transitions[@]}]}"
        awww img "$img" --resize crop \
          --transition-type "$t" --transition-fps 144 --transition-duration 1.2 \
          --transition-bezier .43,1.19,1,.4 --transition-wave 28,14
        ln -sfn "$img" "$STATE/current"
      }

      thumb() {
        local f="$1" t
        t="$THUMBS/$(basename "$f").png"
        [ -f "$t" ] || magick "''${f}[0]" -auto-orient -thumbnail 400x225^ -gravity center -extent 400x225 "$t" 2>/dev/null || true
      }

      case "''${1:-pick}" in
        pick)
          list | xargs -r -d '\n' -P "$(nproc)" -I{} "$0" _thumb {}
          choice=$(list | while IFS= read -r f; do
              n=$(basename "$f")
              printf '%s\0icon\x1f%s\n' "$n" "$THUMBS/$n.png"
            done | rofi -dmenu -i -p "󰸉 " -show-icons -theme-str "$THEME") || exit 0
          if [ -n "$choice" ]; then apply "$WALLDIR/$choice"; fi
          ;;
        random|next)
          cur=$(readlink "$STATE/current" 2>/dev/null || true)
          apply "$(list | grep -vxF "$cur" | shuf -n1)"
          ;;
        set)
          apply "$(realpath "''${2:?usage: wall set <image>}")"
          ;;
        init|restore)
          if [ -e "$STATE/current" ]; then
            apply "$(readlink "$STATE/current")"
          else
            apply "${cfg.defaultWallpaper}"
          fi
          ;;
        _thumb)
          thumb "$2"
          ;;
        *)
          echo "usage: wall [pick|random|set <image>|restore]   (dir: $WALLDIR)"
          ;;
      esac
    '';
  };

  clip = pkgs.writeShellApplication {
    name = "clip";
    runtimeInputs = with pkgs; [ cliphist wl-clipboard config.programs.rofi.package ];
    text = ''
      cliphist list | rofi -dmenu -i -p "󰅍 " -display-columns 2 | cliphist decode | wl-copy
    '';
  };

  shot = pkgs.writeShellApplication {
    name = "shot";
    runtimeInputs = with pkgs; [ grim slurp satty wl-clipboard libnotify coreutils ];
    text = ''
      dir="''${XDG_PICTURES_DIR:-$HOME}/Screenshots"
      mkdir -p "$dir"
      out="$dir/$(date +%Y-%m-%d_%H-%M-%S).png"
      case "''${1:-region}" in
        full)
          grim "$out"
          ;;
        region)
          geom=$(slurp) || exit 0
          grim -g "$geom" "$out"
          ;;
        edit)
          geom=$(slurp) || exit 0
          grim -g "$geom" - | satty --filename - --output-filename "$out"
          exit 0
          ;;
        *)
          echo "usage: shot [region|full|edit]"
          exit 1
          ;;
      esac
      wl-copy < "$out"
      notify-send -a shot -i "$out" "Screenshot saved" "$out"
    '';
  };

  screenrec = pkgs.writeShellApplication {
    name = "screenrec";
    runtimeInputs = with pkgs; [ wf-recorder slurp libnotify procps coreutils ];
    text = ''
      dir="''${XDG_VIDEOS_DIR:-$HOME}/Recordings"
      if pgrep -x wf-recorder >/dev/null; then
        pkill -INT -x wf-recorder
        notify-send -a screenrec "Recording saved" "$dir"
        exit 0
      fi
      mkdir -p "$dir"
      geom=$(slurp) || exit 0
      notify-send -a screenrec "Recording…" "SUPER SHIFT R again to stop"
      exec wf-recorder -g "$geom" -f "$dir/$(date +%Y-%m-%d_%H-%M-%S).mp4"
    '';
  };

  nightlight = pkgs.writeShellApplication {
    name = "nightlight";
    runtimeInputs = with pkgs; [ libnotify coreutils ];
    text = ''
      state="''${XDG_RUNTIME_DIR:-/tmp}/nightlight-on"
      if [ -e "$state" ]; then
        hyprctl hyprsunset identity >/dev/null
        rm -f "$state"
        notify-send -a nightlight "Night light off"
      else
        hyprctl hyprsunset temperature ${toString cfg.nightTemperature} >/dev/null
        touch "$state"
        notify-send -a nightlight "Night light on" "${toString cfg.nightTemperature}K"
      fi
    '';
  };

  # Works with both config backends (hyprlang `dpms off` and Lua `hl.dsp.dpms`)
  dpms = pkgs.writeShellApplication {
    name = "hypr-dpms";
    text = ''
      case "''${1:-}" in
        on) lua=enable ;;
        off) lua=disable ;;
        *) echo "usage: hypr-dpms on|off"; exit 1 ;;
      esac
      if [ "$(hyprctl dispatch dpms "$1" 2>/dev/null)" != "ok" ]; then
        hyprctl dispatch "hl.dsp.dpms({ action = \"$lua\" })" >/dev/null
      fi
    '';
  };

  # ── Extra Hyprland config (appended last, so it wins) ─────────────────────
  qolLua = ''
    -- QoL layer, generated by home/desktop/hypr-qol.nix. Edit there, not here.

    -- SESSION
    -- Starts graphical-session.target so waybar, hypridle, swaync, swayosd,
    -- cliphist, polkit agent, hyprsunset… run when Hyprland is launched from tty.
    hl.env("QT_QPA_PLATFORM", "wayland;xcb")
    hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")
    hl.env("GDK_BACKEND", "wayland,x11,*")
    hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")
    hl.env("MOZ_ENABLE_WAYLAND", "1")

    hl.on("hyprland.start", function()
        hl.exec_cmd("dbus-update-activation-environment --systemd --all && systemctl --user start hyprland-session.target")
        hl.exec_cmd("${getExe wall} init")
        ${optionalString themed ''hl.exec_cmd("theme restore")''}
    end)

    -- LOOK
    hl.config({
        general = {
            border_size = 2,
            col = {
                active_border   = { colors = { "rgba(${c.base0D}ff)", "rgba(${c.base0E}ff)", "rgba(${c.base0C}ff)" }, angle = 45 },
                inactive_border = "rgba(${c.base02}aa)",
            },
            snap = { enabled = true, window_gap = 12, monitor_gap = 12 },
        },

        decoration = {
            dim_special = 0.35,
            shadow = {
                enabled        = true,
                range          = 24,
                render_power   = 3,
                offset         = { 0, 6 },
                color          = "rgba(000000aa)",
                color_inactive = "rgba(00000055)",
            },
            glow = {
                enabled        = true,
                range          = 8,
                render_power   = 3,
                color          = "rgba(${c.base0D}44)",
                color_inactive = "rgba(00000000)",
            },
            blur = {
                enabled           = true,
                variant           = ${toString blurVariants.${cfg.blurVariant}},
                size              = 6,
                passes            = 3,
                vibrancy          = 0.22,
                vibrancy_darkness = 0.1,
                noise             = 0.015,
                contrast          = 0.95,
                popups            = true,
                acrylic           = { tint = "rgba(${c.base0E}1a)" },
            },
        },

        misc = {
            background_color       = "rgb(${c.base00})",
            animate_manual_resizes = true,
            close_special_on_empty = true,
        },

        cursor    = { hide_on_key_press = true },
        binds     = { hide_special_on_workspace_change = true },
        ecosystem = { no_update_news = true, no_donation_nag = true },
    })

    hl.curve("overshot", { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.1 } } })
    hl.curve("snapOut",  { type = "bezier", points = { { 0.36, 0 }, { 0.66, -0.56 } } })
    hl.animation({ leaf = "layersIn",         enabled = true, speed = 3, bezier = "overshot", style = "popin 90%" })
    hl.animation({ leaf = "layersOut",        enabled = true, speed = 2, bezier = "snapOut",  style = "fade" })
    hl.animation({ leaf = "fadeLayersIn",     enabled = true, speed = 2, bezier = "default" })
    hl.animation({ leaf = "fadeLayersOut",    enabled = true, speed = 2, bezier = "default" })
    hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 4, bezier = "overshot", style = "slidevert" })

    -- RULES
    hl.layer_rule({
        name = "glass-layers",
        match = { namespace = "^(waybar|rofi|swaync-control-center|swaync-notification-window|swayosd)$" },
        blur = true,
        ignore_alpha = 0.2,
    })
    hl.window_rule({ name = "suppress-maximize", match = { class = ".*" }, suppress_event = "maximize" })
    hl.window_rule({ name = "no-idle-in-fullscreen", match = { class = ".*" }, idle_inhibit = "fullscreen" })
    hl.window_rule({
        name = "float-utilities",
        match = { class = [[^(pavucontrol|org\.pulseaudio\.pavucontrol|hyprpwcenter|nm-connection-editor|blueman-manager|com\.gabm\.satty|xdg-desktop-portal-gtk)$]] },
        float = true,
        center = true,
    })
    hl.window_rule({
        name = "float-dialogs",
        match = { title = "^(Open File|Open Folder|Save As|Save File|File Upload|Select a File|Choose Files)(.*)$" },
        float = true,
        center = true,
    })
    hl.window_rule({
        name = "picture-in-picture",
        match = { title = "^(Picture-in-Picture|Bild-i-bild)$" },
        float = true,
        pin = true,
        keep_aspect_ratio = true,
    })

    -- BINDS
    hl.bind("SUPER + L",         exec("loginctl lock-session"))
    hl.bind("SUPER + W",         exec("${getExe wall} pick"))
    hl.bind("SUPER + SHIFT + W", exec("${getExe wall} random"))
    hl.bind("SUPER + SHIFT + V", exec("${getExe clip}"))
    hl.bind("SUPER + period",    exec("rofimoji --action copy"))
    hl.bind("SUPER + SHIFT + C", exec("hyprpicker -a -f hex"))
    hl.bind("SUPER + N",         exec("swaync-client -t -sw"))
    hl.bind("SUPER + SHIFT + N", exec("${getExe nightlight}"))
    hl.bind("SUPER + T",         hl.dsp.window.float({ action = "toggle" }))
    hl.bind("SUPER + Z",         hl.dsp.workspace.toggle_special("scratch"))
    hl.bind("SUPER + SHIFT + Z", hl.dsp.window.move({ workspace = "special:scratch" }))
    hl.bind("Print",             exec("${getExe shot} region"))
    hl.bind("SHIFT + Print",     exec("${getExe shot} full"))
    hl.bind("SUPER + Print",     exec("${getExe shot} edit"))
    hl.bind("SUPER + SHIFT + R", exec("${getExe screenrec}"))
    ${optionalString themed ''
    hl.bind("SUPER + SHIFT + T", exec("theme"))
    hl.bind("SUPER + Escape",    exec("powermenu"))''}
    ${optionalString ai.enable ''hl.bind("SUPER + A", exec("kitty --class oterm -e oterm"))''}
    ${optionalString (ai.enable && (ai.webui.enable or false))
      ''hl.bind("SUPER + SHIFT + A", exec("xdg-open http://127.0.0.1:${toString ai.webui.port}"))''}

    hl.bind("XF86AudioRaiseVolume", exec("swayosd-client --output-volume raise"), { locked = true, repeating = true })
    hl.bind("XF86AudioLowerVolume", exec("swayosd-client --output-volume lower"), { locked = true, repeating = true })
    hl.bind("XF86AudioMute",        exec("swayosd-client --output-volume mute-toggle"), { locked = true })
    hl.bind("XF86AudioMicMute",     exec("swayosd-client --input-volume mute-toggle"), { locked = true })
    hl.bind("XF86AudioPlay",        exec("playerctl play-pause"), { locked = true })
    hl.bind("XF86AudioPause",       exec("playerctl play-pause"), { locked = true })
    hl.bind("XF86AudioNext",        exec("playerctl next"), { locked = true })
    hl.bind("XF86AudioPrev",        exec("playerctl previous"), { locked = true })
    hl.bind("CAPS + Caps_Lock",     exec("swayosd-client --caps-lock"), { release = true })
  '';
in
{
  options.desktop.hyprQol = {
    enable = mkEnableOption "Hyprland quality-of-life layer (lock, idle, notifications, OSD, clipboard, wallpapers)";

    monitorConfig = mkOption {
      type = types.nullOr types.path;
      default = null;
      description = "Host-specific Lua file with hl.monitor calls.";
    };

    wallpaperDir = mkOption {
      type = types.str;
      default = "${config.home.homeDirectory}/nixos-config/wallpapers";
      description = "Folder the wallpaper picker browses. Drop images/GIFs in, press SUPER W.";
    };

    defaultWallpaper = mkOption {
      type = types.str;
      default = "${cfg.wallpaperDir}/purple-bomb.png";
      defaultText = literalExpression ''"''${wallpaperDir}/purple-bomb.png"'';
      description = "Wallpaper used before you've picked one (matches the stylix scheme).";
    };

    rotateMinutes = mkOption {
      type = types.ints.unsigned;
      default = 0;
      description = "Switch to a random wallpaper every N minutes. 0 = off.";
    };

    blurVariant = mkOption {
      type = types.enum (attrNames blurVariants);
      default = "acrylic";
      description = ''
        Hyprland ≥0.57 blur variant. Static: kawase, frost, prism, acrylic, haze.
        Animated (more GPU): ripple, drops, water, fluid_jar, heat_shimmer, aurora.
      '';
    };

    lockAfterMinutes = mkOption {
      type = types.ints.positive;
      default = 10;
      description = "Idle minutes before locking. Screens turn off one minute later.";
    };

    nightTemperature = mkOption {
      type = types.ints.positive;
      default = 4000;
      description = "Colour temperature (K) for night light, automatic 21:00–07:00 and on SUPER SHIFT N.";
    };
  };

  config = mkIf cfg.enable {
    # ── Hyprland config ──
    # Hyprland >= 0.57 only reads hyprland.lua. One file: shared, monitors, QoL.
    home.file.".config/hypr/hyprland.lua".text = concatStringsSep "\n" (
      [ (builtins.readFile ../../dotfiles/hypr/hyprland.lua) ]
      ++ optional (cfg.monitorConfig != null) (builtins.readFile cfg.monitorConfig)
      ++ [ qolLua ]
    );

    # The systemd target Hyprland itself doesn't provide when started from tty
    systemd.user.targets.hyprland-session.Unit = {
      Description = "Hyprland compositor session";
      Documentation = [ "man:systemd.special(7)" ];
      BindsTo = [ "graphical-session.target" ];
      Wants = [ "graphical-session-pre.target" ];
      After = [ "graphical-session-pre.target" ];
    };

    # awww replaces hyprpaper (animated transitions + GIF wallpapers)
    systemd.user.services.hyprpaper.Install.WantedBy = mkForce [ ];

    home.packages = (with pkgs; [
      awww
      hyprpicker
      hyprpwcenter      # PipeWire mixer from the Hypr ecosystem
      hyprsysteminfo
      playerctl
      rofimoji
      wtype
      libnotify
      satty
      wf-recorder
    ]) ++ [ wall clip shot screenrec nightlight dpms ];

    # ── Lock + idle ──
    stylix.targets.hyprlock.enable = false; # themed by hand below
    programs.hyprlock = {
      enable = true;
      settings = {
        general = {
          hide_cursor = true;
          ignore_empty_input = true;
        };
        background = [{
          monitor = "";
          path = "screenshot";
          blur_passes = 4;
          blur_size = 7;
          brightness = 0.55;
          vibrancy = 0.2;
          noise = 0.015;
        }];
        input-field = [{
          monitor = "";
          size = "340, 58";
          outline_thickness = 2;
          dots_size = 0.22;
          dots_spacing = 0.35;
          dots_center = true;
          rounding = 16;
          outer_color = "rgba(${c.base0D}ee) rgba(${c.base0E}ee) 45deg";
          inner_color = "rgba(${c.base00}aa)";
          font_color = "rgb(${c.base05})";
          check_color = "rgba(${c.base0A}ee)";
          fail_color = "rgba(${c.base08}ee)";
          fade_on_empty = false;
          placeholder_text = "<span foreground='##${c.base04}'>󰌾  $USER</span>";
          fail_text = "<i>$FAIL <b>($ATTEMPTS)</b></i>";
          shadow_passes = 2;
          position = "0, -140";
          halign = "center";
          valign = "center";
        }];
        label = [
          {
            monitor = "";
            text = "cmd[update:1000] date +'%H:%M'";
            color = "rgba(${c.base05}ee)";
            font_size = 120;
            font_family = monoFont;
            shadow_passes = 2;
            position = "0, 170";
            halign = "center";
            valign = "center";
          }
          {
            monitor = "";
            text = "cmd[update:60000] date +'%A %d %B'";
            color = "rgba(${c.base0D}ee)";
            font_size = 22;
            font_family = monoFont;
            position = "0, 50";
            halign = "center";
            valign = "center";
          }
        ];
      };
    };

    # Overrides the shared hypridle block (which used invalid `listeners`
    # and top-level keys, so it never did anything).
    services.hypridle.settings = mkForce {
      general = {
        lock_cmd = "${pkgs.procps}/bin/pidof hyprlock || ${config.programs.hyprlock.package}/bin/hyprlock";
        before_sleep_cmd = "loginctl lock-session";
        after_sleep_cmd = "${getExe dpms} on";
      };
      listener = [
        {
          timeout = cfg.lockAfterMinutes * 60;
          on-timeout = "loginctl lock-session";
        }
        {
          timeout = cfg.lockAfterMinutes * 60 + 60;
          on-timeout = "${getExe dpms} off";
          on-resume = "${getExe dpms} on";
        }
      ];
    };

    # ── Session services (all start with hyprland-session.target) ──
    services.hyprpolkitagent.enable = true;
    # Same as upstream's unit: wait for a Wayland session, retry on failure
    systemd.user.services.hyprpolkitagent = {
      Unit.ConditionEnvironment = "WAYLAND_DISPLAY";
      Service.Restart = "on-failure";
    };

    services.swaync = {
      enable = true;
      settings = {
        positionX = "right";
        positionY = "top";
        layer = "overlay";
        control-center-width = 420;
        notification-window-width = 400;
        timeout = 6;
        timeout-low = 3;
        timeout-critical = 0;
        fit-to-screen = true;
        hide-on-clear = true;
      };
    };

    services.swayosd.enable = true;

    services.cliphist = {
      enable = true;
      allowImages = true;
    };

    systemd.user.services.wl-clip-persist = {
      Unit = {
        Description = "Keep clipboard contents after the source app closes";
        PartOf = [ "graphical-session.target" ];
        After = [ "graphical-session.target" ];
      };
      Service = {
        ExecStart = "${pkgs.wl-clip-persist}/bin/wl-clip-persist --clipboard regular";
        Restart = "on-failure";
      };
      Install.WantedBy = [ "graphical-session.target" ];
    };

    services.hyprsunset = {
      enable = true;
      settings.profile = [
        { time = "7:00"; identity = true; }
        { time = "21:00"; temperature = cfg.nightTemperature; }
      ];
    };

    systemd.user.services.wall-rotate = mkIf (cfg.rotateMinutes > 0) {
      Unit.Description = "Random wallpaper";
      Service = {
        Type = "oneshot";
        ExecStart = "${getExe wall} random";
      };
    };
    systemd.user.timers.wall-rotate = mkIf (cfg.rotateMinutes > 0) {
      Unit.PartOf = [ "graphical-session.target" ];
      Timer = {
        OnActiveSec = "${toString cfg.rotateMinutes}m";
        OnUnitActiveSec = "${toString cfg.rotateMinutes}m";
      };
      Install.WantedBy = [ "graphical-session.target" ];
    };

    # ── Icons (rofi config already expects Papirus-Dark) ──
    # (stylix renamed iconTheme → icons; support both lock-file vintages)
    stylix.${if options.stylix ? icons then "icons" else "iconTheme"} = {
      enable = true;
      package = pkgs.papirus-icon-theme;
      dark = "Papirus-Dark";
      light = "Papirus-Light";
    };

    # ── Shell must-haves ──
    programs.zoxide = {
      enable = true;
      enableZshIntegration = true;
    };
    programs.direnv = {
      enable = true;
      nix-direnv.enable = true;
      enableZshIntegration = true;
    };
    programs.bat.enable = true;
    programs.eza = {
      enable = true;
      enableZshIntegration = false; # keep the existing `ls` alias
      icons = "auto";
      git = true;
    };
  };
}
