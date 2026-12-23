from pathlib import Path

def apply(base16_colors: dict, host_dotfiles_dir: Path):
    vesktop_config_dir = host_dotfiles_dir / "vesktop"
    vesktop_config_dir.mkdir(parents=True, exist_ok=True)
    theme_path = vesktop_config_dir / "Base16.theme.css"

    # Extract relevant Base16 colors
    background = base16_colors.get("base00", "#000000")
    foreground = base16_colors.get("base05", "#ffffff")
    primary    = base16_colors.get("base0D", "#0000ff")
    accent     = base16_colors.get("base0C", "#00ffff")
    error      = base16_colors.get("base08", "#ff0000")
    warning    = base16_colors.get("base09", "#ffaa00")
    success    = base16_colors.get("base0B", "#00ff00")

    css = f"""/*
 * Base16 Vesktop Theme
 */
:root {{
    --background-primary: {background};
    --background-secondary: {background};
    --background-tertiary: {background};
    --channeltextarea-background: {background};

    --text-normal: {foreground};
    --text-muted: {accent};

    --interactive-normal: {primary};
    --interactive-hover: {accent};

    --status-danger: {error};
    --status-warning: {warning};
    --status-positive: {success};
}}
"""

    theme_path.write_text(css)
    print("✅ Vesktop theme updated at ", theme_path)
