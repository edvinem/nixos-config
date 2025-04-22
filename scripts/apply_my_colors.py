#!/usr/bin/env python3

import sys
import subprocess
import yaml
from pathlib import Path
from typing import Dict
from apps import firefox, hyprland  # Importing modular scripts

# Define paths
THEME_DIR = Path.home() / "nixos-config/colors"
WALLPAPER_DIR = Path.home() / "nixos-config/wallpapers"
DOTFILES_DIR = Path.home() / "nixos-config/dotfiles"
SCRIPT_DIR = Path(__file__).parent.resolve()
FLAKE_HOST = "nvidiahost"

def load_base16_colors(yaml_path: Path) -> dict:
    with open(yaml_path, 'r', encoding="utf-8") as f:
        return yaml.safe_load(f)

if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("Usage: apply_my_colors.py path/to/wallpaper.png [--build]")
        sys.exit(1)

    wallpaper_path = Path(sys.argv[1]).expanduser().resolve()
    if not wallpaper_path.exists():
        print(f"🚫 Wallpaper file not found: {wallpaper_path}")
        sys.exit(1)

    do_build = "--build" in sys.argv

    THEME_DIR.mkdir(parents=True, exist_ok=True)
    yaml_file = THEME_DIR / f"my{wallpaper_path.stem}.yaml"

    if not yaml_file.exists():
        print(f"🚫 YAML theme file not found: {yaml_file}")
        sys.exit(1)

    print(f"💾 Using theme: {yaml_file}")
    base16_colors = load_base16_colors(yaml_file)

    # Apply each app theme
    firefox.apply(base16_colors)
    hyprland.apply(base16_colors, wallpaper_path, do_build)
