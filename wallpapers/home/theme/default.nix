{ config, options, lib, pkgs, ... }:

# ── Theme ─────────────────────────────────────────────────────────────────────
# One source of truth: stylix. Every surface (GTK/Qt, kitty, Firefox, VS Code,
# Hyprland borders, waybar, rofi, hyprlock, swaync, swayosd) derives from the
# active preset's base16 scheme, so nothing is hard-coded anywhere else.
#
#   theme.preset = "purple-bomb";     # default theme at boot
#
# Live switching (no rebuild): SUPER SHIFT T, the 󰏘 button in waybar, or
#   theme                  # picker
#   theme set nord
#   theme list
# Each preset is pre-built as a Home Manager specialisation; switching just
# activates it (≈2 s) and swaps the wallpaper. The choice survives reboots.
#
# Add a preset:
#   theme.presets.dracula = {
#     scheme = "${pkgs.base16-schemes}/share/themes/dracula.yaml";
#     wallpaper = ../../wallpapers/vader.png;
#   };

with lib;

let
  cfg = config.theme;
  c = config.lib.stylix.colors;
  fonts = config.stylix.fonts;
  schemes = "${pkgs.base16-schemes}/share/themes";
  stateDir = "${config.xdg.stateHome}/theme";
  wp = name: ../../wallpapers + "/${name}";

  builtinPresets = {
    purple-bomb = { scheme = ./schemes/purple-bomb.yaml; wallpaper = wp "purple-bomb.png"; };
    catppuccin  = { scheme = "${schemes}/catppuccin-mocha.yaml"; wallpaper = wp "catpuccin_landscape.png"; };
    tokyo-night = { scheme = "${schemes}/tokyo-night-dark.yaml"; wallpaper = wp "wide_tokyonight_skyline.jpg"; };
    rose-pine   = { scheme = "${schemes}/rose-pine.yaml"; wallpaper = wp "japan-purple-blur.png"; };
    gruvbox     = { scheme = "${schemes}/gruvbox-dark-hard.yaml"; wallpaper = wp "gruvbox_retrocity.png"; };
    nord        = { scheme = "${schemes}/nord.yaml"; wallpaper = wp "nord_dark_city.png"; };
    kanagawa    = { scheme = "${schemes}/kanagawa.yaml"; wallpaper = wp "ink_wave.png"; };
  };

  active = cfg.presets.${cfg.preset};

  # Swatches for the picker (accent colours of every preset, computed at eval time)
  # (taken from each specialisation's own stylix palette; only the base
  #  generation's picker is ever used, so specialisations may leave them blank)
  swatches = n:
    let
      s =
        if n == cfg.preset then c
        else if config.specialisation ? ${n} then config.specialisation.${n}.configuration.lib.stylix.colors
        else null;
    in
    optionalString (s != null)
      (concatMapStringsSep " " (k: s.${k}) [ "base0D" "base0E" "base08" "base0A" "base0B" "base0C" ]);

  presetTable = concatStringsSep "\n" (mapAttrsToList
    (n: p: "${n}|${p.wallpaper}|${swatches n}")
    (filterAttrs (n: _: elem n cfg.switcher.presets) cfg.presets));

  # ── theme switcher ─────────────────────────────────────────────────────────
  themeCmd = pkgs.writeShellApplication {
    name = "theme";
    runtimeInputs = with pkgs; [ coreutils gawk imagemagick libnotify procps systemd config.programs.rofi.package ];
    text = ''
      STATE="${stateDir}"
      mkdir -p "$STATE/thumbs"
      PRESETS='${presetTable}'

      field() { printf '%s\n' "$PRESETS" | awk -F'|' -v n="$1" -v f="$2" '$1==n{print $f}'; }
      active() { cat "$STATE/active" 2>/dev/null || true; }

      reload_session() {
        hyprctl reload >/dev/null 2>&1 || true
        pkill -USR1 -x kitty || true
        swaync-client -rs >/dev/null 2>&1 || true
        systemctl --user try-restart waybar.service swayosd.service >/dev/null 2>&1 || true
      }

      apply() {
        local name="$1" base gen wall_img
        if [ -z "$(field "$name" 1)" ]; then
          echo "theme: unknown preset '$name' (try: theme list)" >&2
          exit 1
        fi
        base=$(cat "$STATE/base-generation" 2>/dev/null || true)
        if [ -z "$base" ] || [ ! -x "$base/activate" ]; then
          notify-send -a theme -u critical "Theme switching not ready" "Rebuild once (nh os switch), then try again."
          exit 1
        fi
        gen="$base"
        [ -x "$base/specialisation/$name/activate" ] && gen="$base/specialisation/$name"
        notify-send -a theme -t 1500 "Applying theme" "$name"
        if ! "$gen/activate" >"$STATE/last-activate.log" 2>&1; then
          notify-send -a theme -u critical "Theme failed" "See $STATE/last-activate.log"
          exit 1
        fi
        echo "$name" > "$STATE/chosen"
        wall_img=$(field "$name" 2)
        if command -v wall >/dev/null; then wall set "$wall_img" || true; fi
        reload_session
      }

      pick() {
        local names=() rows="" name wp sw dots cur idx
        cur=$(active)
        while IFS='|' read -r name wp sw; do
          [ -n "$name" ] || continue
          names+=("$name")
          [ -f "$STATE/thumbs/$name.png" ] || magick "''${wp}[0]" -thumbnail 480x270^ -gravity center -extent 480x270 "$STATE/thumbs/$name.png" 2>/dev/null || true
          dots=""
          for hex in $sw; do dots="$dots<span foreground='#$hex'>●</span>"; done
          [ "$name" = "$cur" ] && name="$name  (active)"
          rows+="<b>$name</b>   <span size='large'>$dots</span>\0icon\x1f$STATE/thumbs/''${names[-1]}.png\n"
        done <<< "$PRESETS"
        idx=$(printf '%b' "$rows" | rofi -dmenu -i -markup-rows -format i -p "󰏘 " -show-icons -theme-str \
          'window { width: 70%; } listview { columns: 4; lines: 2; spacing: 14px; } element { orientation: vertical; padding: 10px; border-radius: 14px; } element-icon { size: 220px; } element-text { horizontal-align: 0.5; }') || exit 0
        if [ -n "$idx" ]; then apply "''${names[$idx]}"; fi
      }

      case "''${1:-pick}" in
        pick) pick ;;
        set) apply "''${2:?usage: theme set <preset>}" ;;
        list) printf '%s\n' "$PRESETS" | cut -d'|' -f1 ;;
        current) active ;;
        # On login: re-apply the last picked theme if a rebuild reset it
        restore)
          chosen=$(cat "$STATE/chosen" 2>/dev/null || true)
          if [ -n "$chosen" ] && [ "$chosen" != "$(active)" ]; then apply "$chosen"; fi
          ;;
        *) echo "usage: theme [pick|set <preset>|list|current|restore]" ;;
      esac
    '';
  };

  powermenu = pkgs.writeShellApplication {
    name = "powermenu";
    runtimeInputs = with pkgs; [ hyprshutdown systemd config.programs.rofi.package ];
    text = ''
      choice=$(printf '%s\n' "  Lock" "󰍃  Logout" "󰤄  Suspend" "  Reboot" "⏻  Shutdown" \
        | rofi -dmenu -i -p "⏻ " -theme-str 'window { width: 320px; } listview { lines: 5; }') || exit 0
      case "$choice" in
        *Lock) loginctl lock-session ;;
        *Logout) hyprshutdown -t "Logging out…" ;;
        *Suspend) systemctl suspend ;;
        *Reboot) hyprshutdown -t "Restarting…" --post-cmd "systemctl reboot" ;;
        *Shutdown) hyprshutdown -t "Shutting down…" --post-cmd "systemctl poweroff" ;;
      esac
    '';
  };

  # ── Generated, colour-aware configs ───────────────────────────────────────
  hyprColors = pkgs.writeText "hyprcolors.conf" ''
    # Generated by home/theme — preset: ${cfg.preset}
    general {
        col.active_border = rgba(${c.base0D}ff) rgba(${c.base0E}ff) rgba(${c.base0C}ff) 45deg
        col.inactive_border = rgba(${c.base02}aa)
    }
    misc {
        background_color = rgb(${c.base00})
    }
  '';

  rofiTheme = pkgs.writeText "stylix-glass.rasi" ''
    * {
        bg:        #${c.base00}d9;
        bg-alt:    #${c.base01}cc;
        sel:       #${c.base02}cc;
        fg:        #${c.base05};
        dim:       #${c.base04};
        accent:    #${c.base0D};
        background-color: transparent;
        text-color: @fg;
        font: "${fonts.sansSerif.name} 12";
    }
    window {
        width: 640px;
        padding: 18px;
        border: 1px;
        border-radius: 18px;
        border-color: #${c.base0D}66;
        background-color: @bg;
    }
    mainbox { spacing: 14px; children: [ inputbar, message, listview ]; }
    inputbar {
        padding: 12px 16px;
        spacing: 10px;
        border-radius: 12px;
        background-color: @bg-alt;
        children: [ prompt, entry ];
    }
    prompt { text-color: @accent; }
    entry { placeholder: "Search…"; placeholder-color: @dim; cursor: text; }
    message { padding: 8px 12px; border-radius: 10px; background-color: @bg-alt; }
    listview { lines: 8; columns: 1; spacing: 4px; scrollbar: false; fixed-height: false; }
    element { padding: 8px 12px; spacing: 12px; border-radius: 10px; }
    element normal.normal, element alternate.normal { background-color: transparent; }
    element normal.active, element alternate.active { text-color: @accent; }
    element selected.normal, element selected.active {
        background-color: @sel;
        border: 0 0 0 3px;
        border-color: @accent;
    }
    element-icon { size: 28px; }
    element-text { vertical-align: 0.5; text-color: inherit; }
  '';

  swayosdStyle = pkgs.writeText "swayosd.css" ''
    window#osd {
      padding: 12px 20px;
      border-radius: 999px;
      border: 1px solid alpha(#${c.base0D}, 0.4);
      background: alpha(#${c.base00}, 0.85);
    }
    window#osd #container { margin: 16px; }
    window#osd image, window#osd label { color: #${c.base05}; }
    window#osd progressbar:disabled, window#osd image:disabled { opacity: 0.5; }
    window#osd progressbar { min-height: 6px; border-radius: 999px; background: transparent; border: none; }
    window#osd trough { min-height: inherit; border-radius: inherit; border: none; background: alpha(#${c.base05}, 0.15); }
    window#osd progress { min-height: inherit; border-radius: inherit; border: none; background: #${c.base0D}; }
  '';
in
{
  imports = [ ./waybar.nix ];

  options.theme = {
    enable = mkEnableOption "stylix-driven theme with live preset switching";

    preset = mkOption {
      type = types.str;
      default = "purple-bomb";
      description = "Preset active after a rebuild. Must be a key of theme.presets.";
    };

    presets = mkOption {
      type = types.attrsOf (types.submodule {
        options = {
          scheme = mkOption {
            type = types.either types.path types.str;
            description = "base16 YAML (pkgs.base16-schemes has ~300: ls $(nix build nixpkgs#base16-schemes --print-out-paths)/share/themes)";
          };
          wallpaper = mkOption { type = types.path; };
          polarity = mkOption { type = types.enum [ "dark" "light" ]; default = "dark"; };
        };
      });
      default = { };
      description = "Theme presets. Built-ins: ${concatStringsSep ", " (attrNames builtinPresets)}.";
    };

    switcher = {
      enable = mkOption {
        type = types.bool;
        default = true;
        description = "Pre-build every preset so it can be switched live. Costs some evaluation time per rebuild.";
      };
      presets = mkOption {
        type = types.listOf types.str;
        default = attrNames cfg.presets;
        defaultText = literalExpression "attrNames config.theme.presets";
        description = "Which presets the live switcher offers.";
      };
    };

    _isBase = mkOption {
      type = types.bool;
      default = true;
      internal = true;
    };
  };

  config = mkIf cfg.enable {
    theme.presets = mapAttrs (_: mkDefault) builtinPresets;

    assertions = [{
      assertion = cfg.presets ? ${cfg.preset};
      message = "theme.preset = \"${cfg.preset}\" is not in theme.presets (${concatStringsSep ", " (attrNames cfg.presets)})";
    }];

    # ── stylix ──
    stylix = optionalAttrs (options.stylix ? overlays) {
      overlays.enable = false; # clashes with home-manager.useGlobalPkgs
    } // {
      enable = true;
      autoEnable = true;
      enableReleaseChecks = false;  # stylix master and HM master release tags drift
      base16Scheme = active.scheme;
      image = active.wallpaper;
      polarity = active.polarity;
      imageScalingMode = "fill";

      fonts = {
        monospace = { name = "JetBrainsMono Nerd Font"; package = pkgs.nerd-fonts.jetbrains-mono; };
        sansSerif = { name = "Inter"; package = pkgs.inter; };
        serif = { name = "Noto Serif"; package = pkgs.noto-fonts; };
        emoji = { name = "Noto Color Emoji"; package = pkgs.noto-fonts-color-emoji; };
        sizes = { applications = 12; desktop = 10; popups = 10; terminal = 12; }; # matches vscode.nix (16pt = 12 × 4⁄3)
      };

      cursor = {
        name = "Bibata-Modern-Ice";
        package = pkgs.bibata-cursors;
        size = 24;
      };

      # Translucent, but readable: Hyprland's blur does the glass effect
      opacity = {
        applications = 0.94;
        terminal = 0.86;
        popups = 0.92;
        desktop = 1.0;
      };

      targets = {
        firefox = {
          enable = true;
          profileNames = [ "kww4ax8k.default" ];
          colorTheme.enable = true;
          firefoxGnomeTheme.enable = true;
        };
        # These are themed by hand below / in waybar.nix for a richer look
        rofi.enable = false;
        waybar.enable = false;
        hyprlock.enable = false;
      };
    };

    # ── apps carried over from home/options/stylix.nix ──
    programs.firefox.enable = true;
    programs.firefox.configPath = ".mozilla/firefox";  # keep existing profile (HM default moved to XDG)
    programs.firefox.profiles."kww4ax8k.default".extensions.force = true;

    programs.kitty = {
      enable = true;
      settings = {
        enable_audio_bell = "no";
        remember_window_size = "no";
        window_margin_width = "10";
        window_padding_width = "6";
        confirm_os_window_close = "0";
        shell_integration = "disabled";
        editor = "nvim";
        allow_remote_control = "no";
        disable_ligatures = "never";
        cursor_shape = "beam";
        cursor_trail = "3";              # smear-style animated cursor
        cursor_trail_decay = "0.1 0.4";
        tab_bar_style = "powerline";
        tab_powerline_style = "slanted";
        kitty_mod = "ctrl+shift";
      };
      keybindings = {
        "kitty_mod+c" = "copy_to_clipboard";
        "ctrl+v" = "paste_from_clipboard";
        "kitty_mod+q" = "close_window";
        "kitty_mod+d" = "next_window";
        "kitty_mod+a" = "previous_window";
        "kitty_mod+w" = "move_window_forward";
        "kitty_mod+s" = "move_window_backward";
        "kitty_mod+z" = "new_tab";
        "kitty_mod+x" = "close_tab";
      };
    };

    programs.rofi.theme = "${rofiTheme}";
    services.swayosd.stylePath = mkIf config.services.swayosd.enable "${swayosdStyle}";

    home.file.".config/hypr/hyprcolors.conf".source = mkForce hyprColors;

    home.packages = [ themeCmd powermenu ];

    # ── live switching ──
    specialisation = mkIf cfg.switcher.enable (genAttrs
      (filter (n: n != cfg.preset) cfg.switcher.presets)
      (n: {
        configuration = {
          theme.preset = mkForce n;
          theme._isBase = false;
        };
      }));

    home.activation.themeState = hm.dag.entryAfter [ "writeBoundary" ] (''
      mkdir -p "${stateDir}"
      echo "${cfg.preset}" > "${stateDir}/active"
    '' + optionalString cfg._isBase ''
      echo "$newGenPath" > "${stateDir}/base-generation"
      # A different default preset in Nix wins over an old live pick
      if [ "$(cat "${stateDir}/base-preset" 2>/dev/null)" != "${cfg.preset}" ]; then
        rm -f "${stateDir}/chosen"
      fi
      echo "${cfg.preset}" > "${stateDir}/base-preset"
    '');
  };
}
