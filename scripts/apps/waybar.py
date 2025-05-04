from pathlib import Path
import re

def apply(base16_colors: dict, host_dotfiles_dir: Path):
    waybar_config_dir = host_dotfiles_dir / "waybar"
    template_file = waybar_config_dir / "style.css.template"
    output_file = waybar_config_dir / "style.css"

    if not template_file.exists():
        print(f"❌ Error: {template_file} does not exist.")
        return

    # Mapping from template variable to base16 color
    color_map = {
        "claret": base16_colors["base0B"],
        "old_rose": base16_colors["base08"],
        "taupe_gray": base16_colors["base05"],
        "dim_gray": base16_colors["base03"],
        "gunmetal": base16_colors["base01"],
        "rich_black": base16_colors["base00"]
    }

    content = template_file.read_text()

    for name, hex_value in color_map.items():
        content = re.sub(f"__{name}__", f"#{hex_value}", content)

    output_file.write_text(content)
    print("✅ Waybar theme generated at", output_file)
