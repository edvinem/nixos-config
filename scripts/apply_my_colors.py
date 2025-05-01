#!/usr/bin/env python3

import sys
import subprocess
import yaml
from pathlib import Path
import numpy as np
from PIL import Image
from sklearn.cluster import KMeans

from apps import firefox, hyprland, vscode, stylix

# Paths
THEME_DIR = Path.home() / "nixos-config/colors"
DOTFILES_DIR = Path.home() / "nixos-config/dotfiles"
HOSTS_DIR = Path.home() / "nixos-config/hosts"
ROOT_DOTFILES_DIR = Path.home() / "nixos-config/dotfiles"
WAL_DOTFILES_DIR = Path.home() / "nixos-config/wallpapers"

def extract_dominant_colors(image_path: Path, num_colors: int = 8):
    image = Image.open(image_path).convert('RGB')
    pixels = np.array(image.resize((100, 100))).reshape(-1, 3)
    colors = KMeans(n_clusters=num_colors, random_state=42).fit(pixels).cluster_centers_.astype(int)
    return sorted(colors, key=lambda c: 0.2126*c[0] + 0.7152*c[1] + 0.0722*c[2])

def generate_flavours_yaml(wallpaper_path: Path) -> Path:
    print("🔨 Generating flavours...")

    theme_name = wallpaper_path.stem
    output_path = THEME_DIR / f"flavours_{theme_name}.yaml"
    wallpaper_path = WAL_DOTFILES_DIR / wallpaper_path
    try:
        print(wallpaper_path)
        subprocess.run(
            ["flavours", "generate", "light", f".#{wallpaper_path}"],
            check=True
        )

        # Strip first line from YAML
        with open(output_path, "r") as f:
            lines = f.readlines()
        with open(output_path, "w") as f:
            f.writelines(lines[1:])

        print(f"✅ Flavours YAML generated: {output_path}")
        return output_path

    except subprocess.CalledProcessError:
        print("❌ Failed to generate flavours YAML.")
        return None

def generate_base16_yaml(colors, output_path):
    yaml.dump({f'base{i:02X}': ''.join(f'{c:02x}' for c in color) for i, color in enumerate(colors)}, open(output_path, 'w'))

def load_base16_colors(yaml_path):
    return yaml.safe_load(open(yaml_path))

def rebuild_system(hostname):
    subprocess.run(["sudo", "nixos-rebuild", "switch", "--flake", f".#{hostname}"], check=True)

if __name__ == "__main__":
    if len(sys.argv) < 2 or len(sys.argv) > 3:
        print("Usage: apply_my_16_colors.py path/to/wallpaper.png [hostname-default-nvidiahost]")
        sys.exit(1)

    wallpaper_path = Path(sys.argv[1]).resolve()
    hostname = "nvidiahost"

    if len(sys.argv) == 3:
        hostname = sys.argv[2]
        print("HOSTNAME:", hostname)

    # Determine dotfiles directory
    if hostname == "nvidiahost":
        host_dotfiles_dir = ROOT_DOTFILES_DIR
    else:
        host_dotfiles_dir = HOSTS_DIR / hostname / "dotfiles"

    THEME_DIR.mkdir(parents=True, exist_ok=True)

    stem = wallpaper_path.stem
    yaml_file = THEME_DIR / f"my{stem}.yaml"
    flavours_file = THEME_DIR / f"flavours_{stem}.yaml"

    if not yaml_file.exists():
        colors = extract_dominant_colors(wallpaper_path)
        generate_base16_yaml(colors, yaml_file)

    if not flavours_file.exists():
        generate_flavours_yaml(wallpaper_path)

    base16_colors = load_base16_colors(yaml_file)

    firefox.apply(base16_colors, host_dotfiles_dir)
    hyprland.apply(base16_colors, wallpaper_path, host_dotfiles_dir)
    vscode.apply(base16_colors, host_dotfiles_dir)
    stylix.update_stylix_module(wallpaper_path)

    rebuild_system(hostname)

    hyprland.restart()
    firefox.restart()
