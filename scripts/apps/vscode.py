import json
from pathlib import Path

def apply(base16: dict, host_dotfiles: Path):
    default_settings = Path.home() / "nixos-config/dotfiles/Code/User/settings.json"
    host_settings = host_dotfiles / "Code/User/settings.json"
    settings_path = host_settings if host_settings.exists() else default_settings

    settings = {}
    if settings_path.exists():
        with open(settings_path, "r") as f:
            try:
                settings = json.load(f)
            except json.JSONDecodeError:
                pass

    color_customizations = {
        "editor.background": f"#{base16['base00']}",
        "editor.foreground": f"#{base16['base05']}",
        "activityBar.background": f"#{base16['base00']}",
        "sideBar.background": f"#{base16['base00']}",
    }

    settings["workbench.colorCustomizations"] = color_customizations
    settings_path.parent.mkdir(parents=True, exist_ok=True)
    with open(settings_path, "w") as f:
        json.dump(settings, f, indent=2)

    print(f"✅ VSCode theme updated at {settings_path}")
