#!/usr/bin/env python3

import sys
from pathlib import Path
import textwrap

STYLIX_MODULE_PATH = Path.home() / "nixos-config/home/stylix.nix"

def update_stylix_module(wallpaper_path: Path):
    stem = wallpaper_path.stem
    base16_file = Path.home() / f"nixos-config/colors/flavours_{stem}.yaml"

    config_text = textwrap.dedent(f"""\
    {{ config, pkgs, ... }}:

    {{
      stylix = {{
        enable = true;
        autoEnable = true;

        image = {"../wallpapers/" + wallpaper_path.stem};
        base16Scheme = {"../colors/" + base16_file.stem};

        polarity = "dark";
        
        targets.firefox.enable = false;

        fonts = {{
          monospace = {{
            name = "JetBrainsMono Nerd Font";
            package = pkgs.nerd-fonts.jetbrains-mono;
          }};
          sizes = {{
            applications = 12;
            desktop = 10;
            popups = 10;
            terminal = 12;
          }};
        }};

        cursor = {{
          name = "Bibata-Modern-Ice";
          package = pkgs.bibata-cursors;
          size = 24;
        }};

        imageScalingMode = "fill";
        opacity = {{
          applications = 0.95;
          terminal = 0.9;
          desktop = 1.0;
          popups = 0.95;
        }};
      }};
    }}
    """)

    STYLIX_MODULE_PATH.write_text(config_text)
    print(f"✅ Updated: {STYLIX_MODULE_PATH}")

if __name__ == "__main__":
    if len(sys.argv) != 2:
        print("Usage: apply_stylix.py path/to/wallpaper.png")
        sys.exit(1)

    wallpaper_path = Path(sys.argv[1]).resolve()

    if not wallpaper_path.exists():
        print(f"❌ Wallpaper not found: {wallpaper_path}")
        sys.exit(1)

    update_stylix_module(wallpaper_path)
