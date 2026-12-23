#!/usr/bin/env python3

import sys
import yaml
import numpy as np
from pathlib import Path
from typing import Dict
from PIL import Image
from sklearn.cluster import KMeans
import colorsys

# Constants
THEME_DIR = Path.home() / "nixos-config/colors"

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

def rgb_to_hsv(rgb):
    return colorsys.rgb_to_hsv(*(x / 255 for x in rgb))

def find_closest_by_hue(colors, target_hue_range):
    candidates = []
    for c in colors:
        h, s, v = rgb_to_hsv(c)
        if target_hue_range[0] <= h <= target_hue_range[1] and s > 0.2:
            candidates.append((v, c))
    if candidates:
        return sorted(candidates, reverse=True)[0][1]
    return None

def pick_semantic_colors(colors: list) -> Dict[str, list]:
    semantic = {}

    # Background / foreground
    semantic["base00"] = colors[0]  # Darkest
    semantic["base01"] = colors[1]
    semantic["base02"] = colors[2]
    semantic["base03"] = colors[3]
    semantic["base04"] = colors[4]
    semantic["base05"] = colors[-5]  # Light text
    semantic["base06"] = colors[-4]
    semantic["base07"] = colors[-1]  # Lightest

    # Accent mapping (base08 to base0F)
    hue_targets = {
        "base08": (0.95, 1.0),   # Red
        "base09": (0.05, 0.10),  # Orange
        "base0A": (0.13, 0.18),  # Yellow
        "base0B": (0.25, 0.40),  # Green
        "base0C": (0.45, 0.55),  # Cyan
        "base0D": (0.58, 0.70),  # Blue
        "base0E": (0.75, 0.90),  # Magenta
        "base0F": (0.00, 0.04),  # Brown (or reuse redish)
    }

    used = set(tuple(c) for c in semantic.values())

    for base, (hmin, hmax) in hue_targets.items():
        match = find_closest_by_hue(colors, (hmin, hmax))
        if match is not None and tuple(match) not in used:
            semantic[base] = match
            used.add(tuple(match))
        else:
            # Fallback: pick from remaining colors
            fallback = next((c for c in colors if tuple(c) not in used), None)
            semantic[base] = fallback
            if fallback is not None:
                used.add(tuple(fallback))

    return semantic

def generate_base16_dict_from_semantic(semantic: dict) -> dict:
    base16 = {
        name: ''.join(f'{c:02x}' for c in color)
        for name, color in semantic.items()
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

    print(f"🌈 Extracting colors from: {wallpaper_path.name}")
    colors = extract_dominant_colors(wallpaper_path)

    semantic = pick_semantic_colors(colors)
    base16_manual = generate_base16_dict_from_semantic(semantic)
    yaml_path_manual = THEME_DIR / f"new_manual_{stem}.yaml"
    save_yaml(base16_manual, yaml_path_manual)

    print_colors("Stylix-Compatible Manual Base16", base16_manual)
