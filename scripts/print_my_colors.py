#!/usr/bin/env python3
import sys
import yaml
from pathlib import Path
from PIL import Image
import numpy as np
from sklearn.cluster import KMeans # type: ignore

def extract_dominant_colors(image_path: Path, num_colors: int = 8) -> list:
    image = Image.open(image_path).convert('RGB')
    image = image.resize((100, 100))  # Resize for faster processing
    pixels = np.array(image).reshape(-1, 3)

    kmeans = KMeans(n_clusters=num_colors, random_state=42)
    kmeans.fit(pixels)
    colors = kmeans.cluster_centers_.astype(int)

    # Sort colors by luminance
    def luminance(color):
        r, g, b = color
        return 0.2126 * r + 0.7152 * g + 0.0722 * b

    sorted_colors = sorted(colors, key=luminance)
    return sorted_colors

def generate_base16_yaml(colors: list, output_path: Path):
    base16 = {}
    for i, color in enumerate(colors):
        hex_color = ''.join(f'{c:02x}' for c in color)
        base16[f'base{i:02X}'] = hex_color

    with open(output_path, 'w') as f:
        yaml.dump(base16, f)
    print(f"✅ Saved Base16 YAML to: {output_path}")

def print_colors(base16: dict):
    for name, hex_color in sorted(base16.items()):
        r = int(hex_color[0:2], 16)
        g = int(hex_color[2:4], 16)
        b = int(hex_color[4:6], 16)
        print(f"\033[48;2;{r};{g};{b}m  \033[0m {name} #{hex_color}")

if __name__ == "__main__":
    if len(sys.argv) != 2:
        print("Usage: my_print_colors.py path/to/image.jpg")
        sys.exit(1)

    image_path = Path(sys.argv[1]).expanduser().resolve()
    if not image_path.exists():
        print(f"🚫 Image not found: {image_path}")
        sys.exit(1)

    output_dir = Path.home() / "nixos-config/colors"
    output_dir.mkdir(parents=True, exist_ok=True)
    yaml_path = output_dir / f"my{image_path.stem}.yaml"
    colors = extract_dominant_colors(image_path)
    generate_base16_yaml(colors, yaml_path)

    with open(yaml_path, 'r') as f:
        base16 = yaml.safe_load(f)
    print_colors(base16)
