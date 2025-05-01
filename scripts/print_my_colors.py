#!/usr/bin/env python3

import sys
import subprocess
import yaml
from pathlib import Path
from typing import Dict
import numpy as np
from PIL import Image
from sklearn.cluster import KMeans  # type: ignore

# Modular app theming
from apps import firefox, hyprland, vscode

# Define constants
THEME_DIR = Path.home() / "nixos-config/colors"
WALLPAPER_DIR = Path.home() / "nixos-config/wallpapers"
DOTFILES_DIR = Path.home() / "nixos-config/dotfiles"
FLAKE_HOST = "nvidiahost"

def extract_dominant_colors(image_path: Path, num_colors: int = 16) -> list:
    image = Image.open(image_path).convert('RGB')
    image = image.resize((100, 100))
    pixels = np.array(image).reshape(-1, 3)

    kmeans = KMeans(n_clusters=num_colors, random_state=42)
    kmeans.fit(pixels)
    colors = kmeans.cluster_centers_.astype(int)

    def luminance(color):
        r, g, b = color
        return 0.2126 * r + 0.7152 * g + 0.0722 * b

    return sorted(colors, key=luminance)

def generate_flavours_yaml(colors: list, output_path: Path)
    print("🔨 Generating flavours...")
    try:
        subprocess.run(
            ["flavours", "generate", f".#{output_path}"],
            check=True
        )
        print("✅ System rebuild complete.")
    except subprocess.CalledProcessError:
        print("❌ Failed to rebuild system.")

def generate_base16_yaml(colors: list, output_path: Path):
    base16 = {}
    for i, color in enumerate(colors[:16]):
        hex_color = ''.join(f'{c:02x}' for c in color)
        base16[f'base{i:02X}'] = hex_color

    with open(output_path, 'w') as f:
        yaml.dump(base16, f)
    print(f"✅ Saved Base16 YAML to: {output_path}")

def print_colors(base16: Dict[str, str]):
    print("\n🎨 Theme colors:")
    for name, hex_color in sorted(base16.items()):
        r = int(hex_color[0:2], 16)
        g = int(hex_color[2:4], 16)
        b = int(hex_color[4:6], 16)
        print(f"\033[48;2;{r};{g};{b}m  \033[0m {name} #{hex_color}")

def load_base16_colors(yaml_path: Path) -> dict:
    with open(yaml_path, 'r', encoding="utf-8") as f:
        return yaml.safe_load(f)

def rebuild_system():
    print("🔨 Rebuilding system...")
    try:
        subprocess.run(
            ["sudo", "nixos-rebuild", "switch", "--flake", f".#{FLAKE_HOST}", "--show-trace"],
            check=True
        )
        print("✅ System rebuild complete.")
    except subprocess.CalledProcessError:
        print("❌ Failed to rebuild system.")

if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("Usage: apply_my_colors.py path/to/wallpaper.png [--build] [--restart]")
        sys.exit(1)

    wallpaper_path = Path(sys.argv[1]).expanduser().resolve()
    if not wallpaper_path.exists():
        print(f"🚫 Wallpaper file not found: {wallpaper_path}")
        sys.exit(1)

    do_build = "--build" in sys.argv
    do_restart = "--restart" in sys.argv

    THEME_DIR.mkdir(parents=True, exist_ok=True)
    yaml_file = THEME_DIR / f"my16{wallpaper_path.stem}.yaml"

    if yaml_file.exists():
        print(f"💾 Using cached YAML theme: {yaml_file}")
    else:
        print(f"🌈 Generating theme for wallpaper: {wallpaper_path.name}")
        colors = extract_dominant_colors(wallpaper_path)
        generate_base16_yaml(colors, yaml_file)
        generate_flavours_yaml(colors, yaml_file)

    base16_colors = load_base16_colors(yaml_file)
    print_colors(base16_colors)

    # Apply themes
    firefox.apply(base16_colors)
    hyprland.apply(base16_colors, wallpaper_path)
    vscode.apply(base16_colors)

    # Optionally rebuild the system
    if do_build:
        rebuild_system()

    # Optionally restart apps
    if do_restart:
        hyprland.restart()
        firefox.restart()
