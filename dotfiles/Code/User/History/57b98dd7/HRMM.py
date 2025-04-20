#!/usr/bin/env python3
import yaml
import re
from pathlib import Path

# Configurable
YAML_PATH = Path(__file__).parent / "red_waves.yaml"
FILES_TO_EDIT = {
    "../dotfiles/hypr/hyprland.conf": {
        "col.active_border": "base00",   # ← pull this color
        "col.inactive_border": "base0C"  # ← and this
    },
    # Add more files here later
}

def load_base16_colors(yaml_path):
    with open(yaml_path, 'r') as f:
        return yaml.safe_load(f)

def hex_to_rgba(hex_color, alpha="ee"):
    return f"rgba({hex_color}{alpha})"

def apply_theme(colors, edits):
    for file, replacements in edits.items():
        full_path = (Path(__file__).parent / file).resolve()
        print(f"Updating {full_path}...")

        with open(full_path, 'r') as f:
            lines = f.readlines()

        new_lines = []
        for line in lines:
            for key, base in replacements.items():
                if line.strip().startswith(key):
                    hex_color = colors.get(base, "000000")
                    rgba = hex_to_rgba(hex_color)
                    line = f"    {key} = {rgba}\n"
            new_lines.append(line)

        with open(full_path, 'w') as f:
            f.writelines(new_lines)

if __name__ == "__main__":
    base16_colors = load_base16_colors(YAML_PATH)
    apply_theme(base16_colors, FILES_TO_EDIT)
