### ONYX ###

* Main desktop. UEFI, systemd-boot
* AMD CPU + NVIDIA RTX 3090, 3 monitors (DP-2 1440p@144 main, DP-3, HDMI-A-1 rotated)
* Hyprland, started from tty1 autologin (zsh `profileExtra`)
* Local AI stack (llama-swap + llama.cpp/seppia/Strata, LiteLLM, SearXNG, Open WebUI)

## Rebuild

```sh
nh os switch            # flake path is preset to ~/nixos-config
nh os switch -u         # + update inputs
# plain: sudo nixos-rebuild switch --flake ~/nixos-config#onyx
```

## Layout

| File | What |
|---|---|
| `system.nix` | Host toggles: `desktop.*`, `system.*`, `networking.*`, `ai.local`, … |
| `home.nix` | Home-manager imports + `desktop.hyprQol` / `theme` toggles |
| `dotfiles/hypr/hyprmonitor.lua` | Monitor layout (ONYX only) |
| `../../modules/desktop/qol.nix` | System QoL: hyprlock PAM, fonts, nh, nix-ld, zram, gvfs/udisks |
| `../../modules/ai/llm-gateway.nix` | llama-swap, LiteLLM, SearXNG, dsh, Strata |
| `../../modules/ai/local-ai.nix` | Open WebUI, Ollama (embeddings), oterm |
| `../../home/desktop/hypr-qol.nix` | Hyprland QoL layer (look, binds, lock, idle, notifications…) |
| `../../home/theme/` | Theme: stylix presets, live switcher, waybar, rofi, borders, OSD |

Hyprland 0.57 dropped `hyprland.conf` and only reads `~/.config/hypr/hyprland.lua`.
On ONYX that file is generated from three parts, in this order (last wins):

1. `dotfiles/hypr/hyprland.lua` (shared settings + keybinds)
2. `hosts/onyx/dotfiles/hypr/hyprmonitor.lua` (monitors)
3. the QoL layer in `home/desktop/hypr-qol.nix`

## Keybinds added by the QoL layer

The base keybinds are in `dotfiles/hypr/hyprland.lua`. These are new:

| Keys | Action |
|---|---|
| `SUPER W` / `SUPER SHIFT W` | Wallpaper picker (thumbnail grid) / random wallpaper |
| `SUPER L` | Lock |
| `SUPER SHIFT V` | Clipboard history |
| `SUPER .` | Emoji picker |
| `SUPER SHIFT C` | Colour picker → clipboard |
| `SUPER N` | Notification centre |
| `SUPER SHIFT N` | Night light toggle (also automatic 21:00–07:00) |
| `SUPER T` | Toggle floating |
| `SUPER Z` / `SUPER SHIFT Z` | Scratchpad / send window to scratchpad |
| `Print` / `SHIFT Print` | Region / full screenshot → `~/Screenshots` + clipboard |
| `SUPER Print` | Region screenshot → annotate (satty) |
| `SUPER SHIFT R` | Start/stop screen recording → `~/Recordings` |
| `SUPER A` / `SUPER SHIFT A` | AI chat in terminal (oterm) / Open WebUI in browser |
| `SUPER SHIFT T` | Theme picker |
| `SUPER Escape` | Power menu (lock / logout / suspend / reboot / shutdown) |
| Media / volume / Caps Lock keys | With on-screen display (swayosd) |

## Wallpapers

Drop images or GIFs in `~/nixos-config/wallpapers`, then press `SUPER W`.
Uses `awww` (the successor to swww): animated transitions and GIF wallpapers,
and the last pick is restored on login.

```sh
wall                 # picker
wall random
wall set ~/Pictures/foo.png
```

For auto-rotation, set `desktop.hyprQol.rotateMinutes = 30;` in `home.nix`.
Wallpapers alone don't recolour anything; themes (below) do.

## Theme

Everything is coloured from one base16 scheme through stylix: GTK/Qt, kitty,
Firefox, VS Code, Hyprland borders (an animated rotating gradient), waybar,
rofi, the lock screen, notifications and the volume OSD. No colours are
hard-coded anywhere else.

Built-in presets (each with a matching wallpaper):
`purple-bomb` (default), `catppuccin`, `tokyo-night`, `rose-pine`, `gruvbox`, `nord`, `kanagawa`.

**Switch live, no rebuild:** `SUPER SHIFT T`, the 󰏘 button in waybar, or

```sh
theme                # picker with wallpaper previews + colour swatches
theme set nord
theme list
```

Every preset is pre-built as a Home Manager specialisation, so switching takes
a couple of seconds. Your pick survives reboots and rebuilds (it is re-applied
at login). Already-open GTK/Qt apps pick up the new colours when restarted.
kitty, waybar, Hyprland, notifications and the OSD update immediately.

The default after a rebuild is `theme.preset` in `home.nix`. Changing it
resets any live pick. To add your own preset:

```nix
theme.presets.dracula = {
  scheme = "${pkgs.base16-schemes}/share/themes/dracula.yaml";   # ~300 available
  wallpaper = ../../wallpapers/vader.png;
};
```

If rebuilds feel slow, offer fewer presets:
`theme.switcher.presets = [ "purple-bomb" "nord" ];`
(or `theme.switcher.enable = false;` to turn live switching off).

## Bar

Waybar has three floating glass islands, started with the session:
launcher · workspaces · media | clock (hover for a calendar) |
AI model status · CPU · temperature (Ryzen k10temp) · RAM · volume · network ·
tray · theme · notifications · power.
Click actions: volume → mixer, AI → Open WebUI (right-click: oterm),
launcher right-click → wallpapers.
The old `dotfiles/waybar/*` is not used on ONYX.

## Look

`desktop.hyprQol.blurVariant` picks Hyprland's blur style:
`acrylic` (default), `frost`, `prism` and `haze` are static;
`aurora`, `water`, `drops` and `ripple` are animated and use more GPU.
Window shadows, an inner glow in the stylix accent colour, and blurred
waybar/rofi/notifications are on.

## Local AI

Everything listens on localhost only. The RTX 3090 runs one big model at a time;
asking for another model swaps it in (this replaces `switch-model.bat`).

| Port | What |
|---|---|
| 8080 | Open WebUI |
| 4000 | LiteLLM, used by dsh (needs `LITELLM_API_KEY`) |
| 9292 | llama-swap, OpenAI API without a key; `/ui` shows logs and loaded models |
| 8085 | SearXNG |
| 11434 | Ollama, CPU only, embeddings |

First run, after the reboot into the NVIDIA driver:

```sh
nvidia-smi
ai-secrets-import                          # keys from ~/AI/deploy-dsh.bat → ~/.config/ai
sudo systemctl restart searx-init searx litellm
ai-models-fetch                            # Qwen4-35B-A3B + seppia drafter, 35 GB, resumable
dsh-web
```

| Model | Engine | Context | Files |
|---|---|---|---|
| `qwen4-35b-a3b` (default) | llama.cpp, MTP drafting | 256K | `/srv/ai/models` |
| `qwen4-35b-a3b-seppia` | seppia (beta), DFlash2 drafting, text only | 512K | `/srv/ai/models` |
| `qwen3.8-flash-next-iq2_xs`, `-iq3_xxs` | Strata | 128K | Windows NVMe, read-only |
| `qwen3.8-flash-next-uncensored` | llama.cpp | 32K | Windows NVMe, read-only |

To change the context, set `ai.gateway.qwen4Context` or `ai.gateway.seppia.context`,
and the matching `contextWindow` in `~/.dsh/profiles/web/cordis.patch.yml`.

Logs: `journalctl -u llama-swap -f`, and `/var/cache/llama-swap/strata-*.log`.
GPU load: `nvtop`. Options: `../../modules/ai/llm-gateway.nix`.
