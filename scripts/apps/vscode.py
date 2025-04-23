#!/usr/bin/env python3

import json
from pathlib import Path
from typing import Dict

SETTINGS_PATH = Path.home() / "nixos-config/dotfiles/Code/User/settings.json"

def apply(base16: Dict[str, str]):
    """Apply base16 colors to VSCode via workbench.colorCustomizations."""
    settings = {}

    if SETTINGS_PATH.exists():
        with open(SETTINGS_PATH, "r", encoding="utf-8") as f:
            try:
                settings = json.load(f)
            except json.JSONDecodeError:
                print("⚠️ Could not parse existing settings.json, starting fresh.")

    # Setup color customizations
    color_customizations = settings.get("workbench.colorCustomizations", {})

    # Basic theme elements mapped to your base colors
    color_customizations.update({
        "editor.background": f"#{base16['base00']}",
        "editor.foreground": f"#{base16['base05']}",
        "editorCursor.foreground": f"#{base16['base05']}",
        "editor.lineHighlightBackground": f"#{base16['base01']}",
        "editor.selectionBackground": f"#{base16['base02']}",
        "editor.selectionHighlightBackground": f"#{base16['base03']}80",
        "editorWhitespace.foreground": f"#{base16['base03']}",
        "editorIndentGuide.background1": f"#{base16['base01']}",
        "editorIndentGuide.activeBackground1": f"#{base16['base03']}",

        "activityBar.background": f"#{base16['base00']}",
        "sideBar.background": f"#{base16['base00']}",
        "statusBar.background": f"#{base16['base00']}",
        "tab.activeBackground": f"#{base16['base01']}",
        "tab.inactiveBackground": f"#{base16['base00']}",
        "tab.activeForeground": f"#{base16['base07']}",
        "tab.inactiveForeground": f"#{base16['base04']}",

        "terminal.background": f"#{base16['base00']}",
        "terminal.foreground": f"#{base16['base05']}",
        "terminal.ansiBlack": f"#{base16['base00']}",
        "terminal.ansiRed": f"#{base16['base08']}" if "base08" in base16 else f"#{base16['base05']}",
        "terminal.ansiGreen": f"#{base16['base0B']}" if "base0B" in base16 else f"#{base16['base05']}",
        "terminal.ansiYellow": f"#{base16['base0A']}" if "base0A" in base16 else f"#{base16['base05']}",
        "terminal.ansiBlue": f"#{base16['base0D']}" if "base0D" in base16 else f"#{base16['base05']}",
        "terminal.ansiMagenta": f"#{base16['base0E']}" if "base0E" in base16 else f"#{base16['base05']}",
        "terminal.ansiCyan": f"#{base16['base0C']}" if "base0C" in base16 else f"#{base16['base05']}",
        "terminal.ansiWhite": f"#{base16['base05']}",
        "terminal.ansiBrightBlack": f"#{base16['base03']}",
        "terminal.ansiBrightWhite": f"#{base16['base07']}",
    })

    # Assign back to settings and write file
    settings["workbench.colorCustomizations"] = color_customizations

    SETTINGS_PATH.parent.mkdir(parents=True, exist_ok=True)
    with open(SETTINGS_PATH, "w", encoding="utf-8") as f:
        json.dump(settings, f, indent=2)
        print(f"✅ VSCode theme updated at {SETTINGS_PATH}")
