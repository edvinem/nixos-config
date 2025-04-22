from pathlib import Path
import subprocess
import time

SCRIPT_DIR = Path(__file__).parent.parent.resolve()
DOTFILES_DIR = Path.home() / "nixos-config/dotfiles"

def format_color(hex_color: str, fmt: str, alpha: str = "ee") -> str:
    if fmt == "rgba":
        return f"rgba({hex_color}{alpha})"
    elif fmt == "hex":
        return f"#{hex_color}"
    return hex_color

def apply(colors: dict, wallpaper_path: Path):
    config = {
        SCRIPT_DIR / "../dotfiles/hypr/hyprland.conf": {
            "col.active_border": {"color": "base04", "format": "rgba"},
            "col.inactive_border": {"color": "base00", "format": "rgba"},
        }
    }

    for path, keys in config.items():
        path = Path(path).resolve()
        lines = path.read_text().splitlines()
        new_lines = []

        for line in lines:
            for key, conf in keys.items():
                if line.strip().startswith(key):
                    formatted = format_color(colors[conf["color"]], conf["format"])
                    line = f"    {key} = {formatted}"
            new_lines.append(line)

        path.write_text("\n".join(new_lines) + "\n")
        print(f"✔ Updated Hyprland config: {path}")

    update_hyprpaper_conf(wallpaper_path)

def update_hyprpaper_conf(wallpaper_path: Path):
    conf_path = DOTFILES_DIR / "hypr/hyprpaper.conf"
    if not conf_path.exists():
        print("⚠️ hyprpaper.conf not found.")
        return

    new_lines = []
    for line in conf_path.read_text().splitlines():
        if line.startswith("preload ="):
            new_lines.append(f"preload = {wallpaper_path}")
        elif line.startswith("wallpaper ="):
            monitor = line.split(",")[0]
            new_lines.append(f"{monitor}, {wallpaper_path}")
        else:
            new_lines.append(line)

    conf_path.write_text("\n".join(new_lines) + "\n")
    print(f"✅  Wallpaper path updated in: {conf_path}")

def restart():
    print("🔁 Restarting Hyprpaper...")
    subprocess.run(["pkill", "-f", "hyprpaper"], check=False)
    time.sleep(1)
    subprocess.Popen(["hyprpaper"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
