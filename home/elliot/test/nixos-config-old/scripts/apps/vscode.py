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

    color = lambda name: f"#{base16[name]}"

    color_customizations = {
        # Editor
        "editor.background": color("base00"),
        "editor.foreground": color("base0F"),
        "editorLineNumber.foreground": color("base03"),
        "editorLineNumber.activeForeground": color("base05"),
        "editorCursor.foreground": color("base05"),
        "editor.selectionBackground": color("base02"),
        "#editor.inactiveSelectionBackground": color("base01"),
        "#editor.selectionHighlightBackground": color("base01"),
        "#editor.wordHighlightBackground": color("base02"),
        "#editor.wordHighlightStrongBackground": color("base03"),

        # Tabs
        "tab.activeBackground": color("base00"),
        "tab.inactiveBackground": color("base01"),
        "tab.activeForeground": color("base05"),
        "tab.inactiveForeground": color("base03"),

        # Activity Bar
        "activityBar.background": color("base00"),
        "activityBar.foreground": color("base05"),
        "activityBar.inactiveForeground": color("base03"),

        # Side Bar
        "sideBar.background": color("base00"),
        "sideBar.foreground": color("base05"),
        "sideBarSectionHeader.background": color("base01"),
        "sideBarSectionHeader.foreground": color("base05"),

        # Status Bar
        "statusBar.background": color("base00"),
        "statusBar.foreground": color("base05"),

        # Title Bar
        "titleBar.activeBackground": color("base00"),
        "titleBar.activeForeground": color("base05"),
        "titleBar.inactiveBackground": color("base01"),
        "titleBar.inactiveForeground": color("base03"),

        # Panel
        "panel.background": color("base00"),
        "panel.border": color("base01"),
        "panelTitle.activeForeground": color("base05"),
        "panelTitle.inactiveForeground": color("base03"),

        # Terminal
        "terminal.background": color("base00"),
        "terminal.foreground": color("base05"),
        "terminalCursor.foreground": color("base05"),

        # Git Decorations
        "gitDecoration.modifiedResourceForeground": color("base0A"),
        "gitDecoration.deletedResourceForeground": color("base08"),
        "gitDecoration.untrackedResourceForeground": color("base0B"),

        # Notifications
        "notifications.background": color("base01"),
        "notifications.foreground": color("base05"),

        # Scrollbar
        "scrollbarSlider.background": f"{color('base03')}80",  # 50% opacity
        "scrollbarSlider.hoverBackground": f"{color('base03')}B3",  # 70% opacity

        # Editor Groups & Borders
        "editorGroup.border": color("base01"),
        "editorGroupHeader.tabsBackground": color("base00"),
        "editorGroupHeader.noTabsBackground": color("base00"),
    }

    settings["workbench.colorCustomizations"] = color_customizations
    settings_path.parent.mkdir(parents=True, exist_ok=True)
    with open(settings_path, "w") as f:
        json.dump(settings, f, indent=2)

    print(f"✅ VSCode theme updated at {settings_path}")
