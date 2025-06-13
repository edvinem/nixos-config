#!/usr/bin/env python3

import sys
import yaml
import numpy as np
from pathlib import Path
from typing import Dict
from PIL import Image
from sklearn.cluster import KMeans  # type: ignore

# Constants
THEME_DIR = Path.home() / "nixos-config/colors"

# Här styr du din manuella mapping
BASE16_MAPPING = [
    0, 0, 2, 3, 4, 15, 6, 7,   # base00 - base07
    8, 9, 10, 11, 12, 13, 14, 15  # base08 - base0F
]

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

def generate_base16_dict(colors: list, mapping=None) -> dict:
    if mapping is None:
        mapping = list(range(16))

    base16 = {
        f'base{i:02X}': ''.join(f'{c:02x}' for c in colors[mapping[i]])
        for i in range(16)
    }
    return base16

def save_yaml(base16: dict, output_path: Path):
    with open(output_path, 'w') as f:
        yaml.dump(base16, f)
    print(f"✅ Saved Base16 YAML to: {output_path}")

def print_colors(title: str, base16: Dict[str, str]):
    print(f"\n🎨 {title}")
    for name, hex_color in sorted(base16.items()):
        if not name.startswith("base") or len(hex_color) != 6:
            continue
        r = int(hex_color[0:2], 16)
        g = int(hex_color[2:4], 16)
        b = int(hex_color[4:6], 16)
        print(f"\033[48;2;{r};{g};{b}m  \033[0m {name} #{hex_color}")

def load_base16_colors(yaml_path: Path) -> dict:
    with open(yaml_path, 'r', encoding="utf-8") as f:
        return yaml.safe_load(f)

if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("Usage: generate_base16.py path/to/wallpaper.png")
        sys.exit(1)

    wallpaper_path = Path(sys.argv[1]).expanduser().resolve()
    if not wallpaper_path.exists():
        print(f"🚫 Wallpaper file not found: {wallpaper_path}")
        sys.exit(1)

    THEME_DIR.mkdir(parents=True, exist_ok=True)
    stem = wallpaper_path.stem

    # Kör extraktionen
    print(f"🌈 Extracting colors from: {wallpaper_path.name}")
    colors = extract_dominant_colors(wallpaper_path)

    # Original base16 (automatisk mappning)
    base16_auto = generate_base16_dict(colors)
    yaml_path_auto = THEME_DIR / f"auto_{stem}.yaml"
    save_yaml(base16_auto, yaml_path_auto)

    # Manuell base16 (din mapping)
    base16_manual = generate_base16_dict(colors, BASE16_MAPPING)
    yaml_path_manual = THEME_DIR / f"manual_{stem}.yaml"
    save_yaml(base16_manual, yaml_path_manual)

    # Print båda för jämförelse
    print_colors("Auto-generated Base16 Colors", base16_auto)
    print_colors("Manual-mapped Base16 Colors", base16_manual)
