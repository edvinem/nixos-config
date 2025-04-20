#!/usr/bin/env python3

import sys
import subprocess
import yaml
from pathlib import Path

def generate_yaml_from_wallpaper(wallpaper_path: Path, output_yaml_path: Path):
    print(f"🧪 Generating base16 scheme with Flavours for {wallpaper_path.name}...")

    result = subprocess.run(
        ["flavours", "generate", "dark", str(wallpaper_path), "--stdout"],
        capture_output=True,
        text=True,
        check=True
    )

    lines = result.stdout.splitlines()
    cleaned_yaml = "\n".join(lines[1:])  # Remove first line
    output_yaml_path.write_text(cleaned_yaml)
    print(f"✅ Saved theme to: {output_yaml_path}")

def load_base16_yaml(yaml_path: Path) -> dict:
    with open(yaml_path, 'r', encoding="utf-8") as f:
        return yaml.safe_load(f)

def print_colors(base16: dict):
    colors = {k: str(v).strip('"') for k, v in base16.items() if k.lower().startswith("base")}
    for name, hex_color in sorted(colors.items()):
        r = int(hex_color[0:2], 16)
        g = int(hex_color[2:4], 16)
        b = int(hex_color[4:6], 16)
        print(f"\033[48;2;{r};{g};{b}m  \033[0m {name} #{hex_color}")

if __name__ == "__main__":
    if len(sys.argv) != 2:
        print("Usage: print_colors.py path/to/wallpaper.jpg")
        sys.exit(1)

    wallpaper_path = Path(sys.argv[1]).expanduser().resolve()
    if not wallpaper_path.exists():
        print(f"🚫 Wallpaper not found: {wallpaper_path}")
        sys.exit(1)

    # Save YAML in ~/nixos-config/colors
    output_dir = Path.home() / "nixos-config/colors"
    yaml_path = output_dir / f"{wallpaper_path.stem}.yaml"

    if not yaml_path.exists():
        generate_yaml_from_wallpaper(wallpaper_path, yaml_path)
    else:
        print(f"🎨 Using existing theme: {yaml_path}")

    base16 = load_base16_yaml(yaml_path)
    print_colors(base16)
