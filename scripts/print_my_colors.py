#!/usr/bin/env python3

import sys
import subprocess
import yaml
from pathlib import Path
from typing import Dict
import numpy as np
from PIL import Image
from sklearn.cluster import KMeans  # type: ignore
import shutil

# Constants
THEME_DIR = Path.home() / "nixos-config/colors"
WALLPAPER_DIR = Path.home() / "nixos-config/wallpapers"
FLAVOURS_YAML_SRC = Path.home() / ".local/share/flavours/base16/schemes/generated/generated.yaml"

def extract_dominant_colors(image_path: Path, num_colors: int = 16) -> list:
    image = Image.open(image_path).convert('RGB')
    image = image.resize((100, 100))
    pixels = np.array(image).reshape(-1, 3)

    kmeans = KMeans(n_clusters=num_colors, random_state=42, n_init='auto')
    kmeans.fit(pixels)
    colors = kmeans.cluster_centers_.astype(int)

    def luminance(color):
        r, g, b = color
        return 0.2126 * r + 0.7152 * g + 0.0722 * b

    return sorted(colors, key=luminance)

def generate_flavours_yaml(wallpaper_path: Path, output_path: Path):
    print("🔨 Generating flavours YAML...")
    try:
        subprocess.run(
            ["flavours", "generate", "light", str(wallpaper_path)],
            check=True
        )
        if not FLAVOURS_YAML_SRC.exists():
            raise FileNotFoundError("Expected flavours.yaml not found.")

        shutil.copy(FLAVOURS_YAML_SRC, output_path)

        # Strip first line (---)
        with open(output_path, "r") as f:
            lines = f.readlines()
        with open(output_path, "w") as f:
            f.writelines(lines[1:])

        print(f"✅ Saved flavours YAML to: {output_path}")
    except Exception as e:
        print(f"❌ Failed to generate flavours YAML: {e}")

def generate_base16_yaml(colors: list, output_path: Path):
    if len(colors) != 16:
        print(f"❌ Expected 16 colors, got {len(colors)}. Aborting.")
        sys.exit(1)

    base16 = {
        f'base{i:02X}': ''.join(f'{c:02x}' for c in color)
        for i, color in enumerate(colors)
    }

    with open(output_path, 'w') as f:
        yaml.dump(base16, f)
    print(f"✅ Saved Base16 YAML to: {output_path}")

def print_colors(title: str, base16: Dict[str, str]):
    print(f"\n🎨 {title}")
    for name, hex_color in sorted(base16.items()):
        if not name.startswith("base") or len(hex_color) != 6:
            continue  # skip non-color keys or malformed entries
        r = int(hex_color[0:2], 16)
        g = int(hex_color[2:4], 16)
        b = int(hex_color[4:6], 16)
        print(f"\033[48;2;{r};{g};{b}m  \033[0m {name} #{hex_color}")


def load_base16_colors(yaml_path: Path) -> dict:
    with open(yaml_path, 'r', encoding="utf-8") as f:
        return yaml.safe_load(f)

if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("Usage: print_my_colors.py path/to/wallpaper.png")
        sys.exit(1)

    wallpaper_path = Path(sys.argv[1]).expanduser().resolve()
    if not wallpaper_path.exists():
        print(f"🚫 Wallpaper file not found: {wallpaper_path}")
        sys.exit(1)

    THEME_DIR.mkdir(parents=True, exist_ok=True)
    stem = wallpaper_path.stem
    my_yaml_path = THEME_DIR / f"my_{stem}.yaml"
    flavours_yaml_path = THEME_DIR / f"flavours_{stem}.yaml"

    if not my_yaml_path.exists():
        print(f"🌈 Generating Base16 colors from wallpaper: {wallpaper_path.name}")
        colors = extract_dominant_colors(wallpaper_path)
        generate_base16_yaml(colors, my_yaml_path)
    else:
        print(f"💾 Using cached Base16 YAML: {my_yaml_path}")

    if not flavours_yaml_path.exists():
        generate_flavours_yaml(wallpaper_path, flavours_yaml_path)
    else:
        print(f"💾 Using cached flavours YAML: {flavours_yaml_path}")

    my_colors = load_base16_colors(my_yaml_path)
    flavours_colors = load_base16_colors(flavours_yaml_path)

    print_colors("My Extracted Base16 Colors", my_colors)
    print_colors("Flavours-Generated Colors", flavours_colors)
