#!/usr/bin/env python3

import sys
import subprocess
import yaml
from pathlib import Path
import numpy as np
from PIL import Image
from sklearn.cluster import KMeans

from apps import firefox, hyprland, vscode

# Paths
THEME_DIR = Path.home() / "nixos-config/colors"
DOTFILES_DIR = Path.home() / "nixos-config/dotfiles"
HOSTS_DIR = Path.home() / "nixos-config/hosts"
ROOT_DOTFILES_DIR = Path.home() / "nixos-config/dotfiles"

def extract_dominant_colors(image_path: Path, num_colors: int = 8):
    image = Image.open(image_path).convert('RGB')
    pixels = np.array(image.resize((100, 100))).reshape(-1, 3)
    colors = KMeans(n_clusters=num_colors, random_state=42).fit(pixels).cluster_centers_.astype(int)
    return sorted(colors, key=lambda c: 0.2126*c[0] + 0.7152*c[1] + 0.0722*c[2])

def generate_flavours_yaml(colors: list, output_path: Path):
    print("🔨 Generating flavours...")
    try:
        subprocess.run(
            ["flavours", "generate", f".#{output_path}"],
            check=True
        )
        print("✅ System rebuild complete.")
    except subprocess.CalledProcessError:
        print("❌ Failed to rebuild system.")

def generate_base16_yaml(colors, output_path):
    yaml.dump({f'base{i:02X}': ''.join(f'{c:02x}' for c in color) for i, color in enumerate(colors)}, open(output_path, 'w'))

def load_base16_colors(yaml_path):
    return yaml.safe_load(open(yaml_path))

def rebuild_system(hostname):
    subprocess.run(["sudo", "nixos-rebuild", "switch", "--flake", f".#{hostname}"], check=True)

if __name__ == "__main__":

    if 2 < len(sys.argv) or len(sys.argv) > 3 :
        print("Usage: apply_my_16_colors.py path/to/wallpaper.png [hostname-default-root]")
        sys.exit(1)

    wallpaper_path = Path(sys.argv[1]).resolve()
    hostname = "nvidiahost"

    if len(sys.argv) > 2:
        hostname = sys.argv[2]
        print("HOSTNAME: ", hostname)


    # Determine dotfiles directory
    if hostname == "nvidiahost":
        host_dotfiles_dir = ROOT_DOTFILES_DIR
    else:
        host_dotfiles_dir = HOSTS_DIR / hostname / "dotfiles"

    yaml_file = THEME_DIR / f"my{wallpaper_path.stem}.yaml"
    flavours_file = THEME_DIR / f""
    THEME_DIR.mkdir(parents=True, exist_ok=True)

    if not yaml_file.exists():
        colors = extract_dominant_colors(wallpaper_path)
        generate_base16_yaml(colors, yaml_file)
        generate_flavours_yaml(colors, yaml_file)

    base16_colors = load_base16_colors(yaml_file)

    # Apply themes with optional host overrides
    firefox.apply(base16_colors, host_dotfiles_dir)
    hyprland.apply(base16_colors, wallpaper_path, host_dotfiles_dir)
    vscode.apply(base16_colors, host_dotfiles_dir)

    rebuild_system(hostname)


    hyprland.restart()
    firefox.restart()
