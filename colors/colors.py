#!/usr/bin/env python3

import sys
import yaml
from pathlib import Path

# Default path if no argument is passed
yaml_path = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).parent / "red_waves.yaml"

if not yaml_path.exists():
    print(f"YAML file not found: {yaml_path}")
    sys.exit(1)

# Load YAML
with open(yaml_path, 'r') as f:
    data = yaml.safe_load(f)

# Filter only base0X keys
colors = {k: v.strip('"') for k, v in data.items() if k.lower().startswith("base")}

for name, hex_color in colors.items():
    r = int(hex_color[0:2], 16)
    g = int(hex_color[2:4], 16)
    b = int(hex_color[4:6], 16)
    print(f"\033[48;2;{r};{g};{b}m  \033[0m {name} #{hex_color}")
