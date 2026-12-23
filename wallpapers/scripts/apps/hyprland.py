from pathlib import Path
import subprocess
import time

SCRIPT_DIR = Path(__file__).parent.parent.resolve()
WAL_DOTFILES_DIR = Path.home() / "nixos-config/"

def format_color(hex_color: str, fmt: str, alpha: str = "ee") -> str:
    return f"rgba({hex_color}{alpha})" if fmt == "rgba" else f"#{hex_color}"

def apply(colors: dict, wallpaper_path: Path, host_dotfiles: Path):
    config_path = host_dotfiles / "hypr/hyprcolors.conf"
    default_path = SCRIPT_DIR / "../dotfiles/hypr/hyprcolors.conf"
    target_path = config_path if config_path.exists() else default_path

    lines = target_path.read_text().splitlines()
    new_lines = []
    color_keys = {
        "col.active_border": {"color": "base04", "format": "rgba"},
        "col.inactive_border": {"color": "base00", "format": "rgba"},
    }

    for line in lines:
        for key, conf in color_keys.items():
            if line.strip().startswith(key):
                formatted = format_color(colors[conf["color"]], conf["format"])
                line = f"    {key} = {formatted}"
        new_lines.append(line)

    target_path.write_text("\n".join(new_lines) + "\n")
    print(f"✔ Updated Hyprland config: {target_path}")
    wallpaper_path = WAL_DOTFILES_DIR / Path(wallpaper_path)

    update_hyprpaper_conf(wallpaper_path, host_dotfiles)

def update_hyprpaper_conf(wallpaper_path: Path, host_dotfiles: Path):
    conf_path = host_dotfiles / "hypr/hyprpaper.conf"
    default_path = SCRIPT_DIR / "../dotfiles/hypr/hyprpaper.conf"
    target_path = conf_path if conf_path.exists() else default_path

    lines = target_path.read_text().splitlines()
    new_lines = []
    for line in lines:
        if line.startswith("preload ="):
            new_lines.append(f"preload = {wallpaper_path}")
        elif line.startswith("wallpaper ="):
            monitor = line.split(",")[0]
            new_lines.append(f"{monitor}, {wallpaper_path}")
        else:
            new_lines.append(line)

    target_path.write_text("\n".join(new_lines) + "\n")
    print(f"✅ Wallpaper path updated in: {target_path}")

def restart():
    subprocess.run(["pkill", "-f", "hyprpaper"], check=False)
    time.sleep(1)
    subprocess.Popen(["hyprpaper"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
