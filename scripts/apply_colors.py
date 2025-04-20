#!/usr/bin/env python3

import sys
import subprocess
import yaml
from pathlib import Path
from typing import Dict

# Where to store generated YAML themes
THEME_DIR = Path.home() / "nixos-config/colors"
WALLPAPER_DIR = Path.home() / "nixos-config/wallpapers"
DOTFILES_DIR = Path.home() / "nixos-config/dotfiles"
SCRIPT_DIR = Path(__file__).parent.resolve()
FLAKE_HOST = "nvidiahost"

# Files to modify for colors
THEME_CONFIG: Dict[str, Dict[str, Dict[str, str]]] = {
    "../dotfiles/hypr/hyprland.conf": {
        "col.active_border": {"color": "base08", "format": "rgba"},
        "col.inactive_border": {"color": "base00", "format": "rgba"},
    },
}

def run_flavours(wallpaper_path: Path, yaml_path: Path):
    print(f"🎨 Generating base16 YAML using Flavours from: {wallpaper_path.name}")
    result = subprocess.run(
        ["flavours", "generate", "dark", str(wallpaper_path), "--stdout"],
        capture_output=True,
        text=True,
        check=True
    )
    lines = result.stdout.splitlines()
    cleaned = "\n".join(lines[1:])  # Remove first line
    yaml_path.write_text(cleaned)
    print(f"✅ Saved cleaned YAML to: {yaml_path}")

def load_base16_colors(yaml_path: Path) -> dict:
    with open(yaml_path, 'r', encoding="utf-8") as f:
        return yaml.safe_load(f)

def format_color(hex_color: str, fmt: str, alpha: str = "ee") -> str:
    if fmt == "rgba":
        return f"rgba({hex_color}{alpha})"
    elif fmt == "hex":
        return f"#{hex_color}"
    else:
        raise ValueError(f"Unknown color format: {fmt}")

def apply_theme(colors: dict, config: Dict[str, Dict[str, Dict[str, str]]]):
    for rel_path, keys in config.items():
        file_path = (SCRIPT_DIR / rel_path).resolve()
        print(f"🔧 Updating {file_path}...")
        with open(file_path, 'r') as f:
            lines = f.readlines()

        new_lines = []
        for line in lines:
            stripped = line.strip()
            for key, conf in keys.items():
                if stripped.startswith(key):
                    base = conf["color"]
                    fmt = conf["format"]
                    hex_color = colors.get(base, "000000")
                    formatted = format_color(hex_color, fmt)
                    line = f"    {key} = {formatted}\n"
            new_lines.append(line)

        with open(file_path, 'w') as f:
            f.writelines(new_lines)

        print(f"✔ Applied colors to: {file_path}")

def update_hyprpaper_conf(wallpaper_path: Path):
    hyprpaper_conf = DOTFILES_DIR / "hypr/hyprpaper.conf"
    print(f"🖼 Updating wallpaper path in: {hyprpaper_conf}")

    if not hyprpaper_conf.exists():
        print(f"⚠️ hyprpaper.conf not found at: {hyprpaper_conf}")
        return

    lines = hyprpaper_conf.read_text().splitlines()
    new_lines = []
    for line in lines:
        if line.startswith("preload ="):
            new_lines.append(f"preload = {wallpaper_path}")
        elif line.startswith("wallpaper ="):
            monitor = line.split(",")[0].strip()
            new_lines.append(f"{monitor}, {wallpaper_path}")
        else:
            new_lines.append(line)

    hyprpaper_conf.write_text("\n".join(new_lines) + "\n")
    print(f"✅ Wallpaper path updated in hyprpaper.conf")

def restart_hyprpaper():
    print("🔁 Restarting Hyprpaper...")
    try:
        subprocess.run(["pkill", "hyprpaper"], check=False)
        subprocess.Popen(["hyprpaper"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        print("✅ Hyprpaper restarted.")
    except Exception as e:
        print(f"❌ Failed to restart Hyprpaper: {e}")

def rebuild_system():
    print("🔨 Rebuilding system...")
    try:
        subprocess.run(
            ["sudo", "nixos-rebuild", "switch", "--flake", f".#{FLAKE_HOST}", "--show-trace"],
            check=True
        )
        print("✅ System rebuild complete.")
        restart_hyprpaper()
    except subprocess.CalledProcessError:
        print("❌ Failed to rebuild system.")

if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("Usage: apply_theme.py path/to/wallpaper.png [--build]")
        sys.exit(1)

    wallpaper_path = Path(sys.argv[1]).expanduser().resolve()
    if not wallpaper_path.exists():
        print(f"🚫 Wallpaper file not found: {wallpaper_path}")
        sys.exit(1)

    do_build = "--build" in sys.argv

    THEME_DIR.mkdir(parents=True, exist_ok=True)
    yaml_file = THEME_DIR / f"{wallpaper_path.stem}.yaml"

    if yaml_file.exists():
        print(f"💾 Using cached YAML theme: {yaml_file}")
    else:
        run_flavours(wallpaper_path, yaml_file)

    base16_colors = load_base16_colors(yaml_file)
    apply_theme(base16_colors, THEME_CONFIG)
    update_hyprpaper_conf(wallpaper_path)

    if do_build:
        rebuild_system()
    else:
        restart_hyprpaper()
