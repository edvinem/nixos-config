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
        "workspace_bg": base16_colors["base00"],              # general module background
        "workspace_active_bg": base16_colors["base00"],       # active workspace
        "workspace_focused_bg": base16_colors["base00"],      # focused workspace
        "hover_fg": base16_colors["base0C"],                  # hover text
        "module_bg": base16_colors["base00"],                 # reused for modules
        "media_playing_bg": base16_colors["base00"],          # mpris playing
        "text": base16_colors["base0C"]
    }


    content = template_file.read_text()

    for name, hex_value in color_map.items():
        content = re.sub(f"__{name}__", f"#{hex_value}", content)

    output_file.write_text(content)
    output_file = Path.home() / ".config/waybar/style.css"
    output_file.write_text(content)
    print("✅ Waybar theme generated at", output_file)
