#!/usr/bin/env python3

import sys
import subprocess
import yaml
from pathlib import Path
import numpy as np
from PIL import Image
from sklearn.cluster import KMeans
import shutil
from apps import firefox, hyprland, vscode, stylix, rofi, kitty, waybar, vesktop

# Paths
THEME_DIR = Path.home() / "nixos-config/colors"
DOTFILES_DIR = Path.home() / "nixos-config/dotfiles"
HOSTS_DIR = Path.home() / "nixos-config/hosts"
ROOT_DOTFILES_DIR = Path.home() / "nixos-config/dotfiles"
WAL_DOTFILES_DIR = Path.home() / "nixos-config/wallpapers"

def extract_dominant_colors(image_path: Path, num_colors: int = 16):
    image = Image.open(image_path).convert('RGB')
    pixels = np.array(image.resize((100, 100))).reshape(-1, 3)
    kmeans = KMeans(n_clusters=num_colors, random_state=42, n_init='auto')
    colors = kmeans.fit(pixels).cluster_centers_.astype(int)
    return sorted(colors, key=lambda c: 0.2126*c[0] + 0.7152*c[1] + 0.0722*c[2])  # sort by brightness

def generate_flavours_yaml(wallpaper_path):
    theme_name = wallpaper_path.stem
    source_path = Path.home() / ".local/share/flavours/base16/schemes/generated/generated.yaml"
    output_path = THEME_DIR / f"flavours_{theme_name}.yaml"

    print("Copying generated YAML from:", source_path)

    try:
        subprocess.run(
            ["flavours", "generate", "light", str(wallpaper_path)],
            check=True
        )

        if not source_path.exists():
            raise FileNotFoundError(f"Expected file not found: {source_path}")

        shutil.copy(source_path, output_path)

        # Strip first line (---)
        with open(output_path, "r") as f:
            lines = f.readlines()
        with open(output_path, "w") as f:
            f.writelines(lines[1:])

        print(f"✅ Generated theme copied to {output_path}")
    except subprocess.CalledProcessError:
        print("❌ Failed to generate flavours YAML.")
    except FileNotFoundError as e:
        print(f"❌ {e}")

def generate_base16_yaml(colors, output_path):
    if len(colors) != 16:
        print(f"❌ Expected 16 colors, got {len(colors)}. Aborting.")
        sys.exit(1)

    base16 = {
        f'base{i:02X}': ''.join(f'{c:02x}' for c in color)
        for i, color in enumerate(colors)
    }

    with open(output_path, 'w') as f:
        yaml.dump(base16, f)

def load_base16_colors(yaml_path):
    return yaml.safe_load(open(yaml_path))

def rebuild_system(hostname):
    subprocess.run(["sudo", "nixos-rebuild", "switch", "--flake", f".#{hostname}"], check=True)

if __name__ == "__main__":
    if len(sys.argv) < 2 or len(sys.argv) > 3:
        print("Usage: apply_my_16_colors.py path/to/wallpaper.png [hostname-default-nvidiahost]")
        sys.exit(1)

    wallpaper_path = Path(sys.argv[1])
    print("First: ", wallpaper_path.stem)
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
    yaml_file = THEME_DIR / f"my_{stem}.yaml"
    flavours_file = THEME_DIR / f"flavours_{stem}.yaml"

    if not yaml_file.exists():
        colors = extract_dominant_colors(wallpaper_path, num_colors=16)
        if len(colors) != 16:
            print(f"❌ Expected 16 colors, got {len(colors)}. Aborting.")
            sys.exit(1)
        generate_base16_yaml(colors, yaml_file)
        subprocess.run(
            ["git", "add", "."],
            check=True
        )


    if not flavours_file.exists():
        generate_flavours_yaml(wallpaper_path)
        subprocess.run(
            ["git", "add", "."],
            check=True
        )

    base16_colors = load_base16_colors(yaml_file)
    flavour_colors = load_base16_colors(flavours_file)

    #firefox.apply(base16_colors, host_dotfiles_dir)
    hyprland.apply(base16_colors, wallpaper_path, host_dotfiles_dir)
    #vscode.apply(base16_colors, host_dotfiles_dir)
    #stylix.update_stylix_module(wallpaper_path)
    #rofi.apply(base16_colors, host_dotfiles_dir)
    #kitty.apply(base16_colors, host_dotfiles_dir)
    #waybar.apply(base16_colors, host_dotfiles_dir)
    #vesktop.apply(base16_colors, host_dotfiles_dir)

    rebuild_system(hostname)

    hyprland.restart()
    firefox.restart()
