from pathlib import Path
import subprocess
import time

def apply(colors: dict, host_dotfiles: Path):
    default_dir = Path.home() / "nixos-config/dotfiles/firefox/default/chrome"
    chrome_dir = host_dotfiles / "firefox/default/chrome"

    firefox_chrome_dir = chrome_dir if chrome_dir.exists() else default_dir
    firefox_chrome_dir.mkdir(parents=True, exist_ok=True)
    userchrome_path = firefox_chrome_dir / "userChrome.css"

    def get(c: str, fallback: str = "ffffff") -> str:
        return colors.get(c, fallback)

    css = f"""
    :root {{
        --toolbar-bgcolor: #{get('base00')};
        --lwt-accent-color: #{get('base05')};
        --lwt-text-color: #{get('base07')};
        --chrome-content-separator-color: #{get('base07')};

        --tab-selected-bg: #{get('base05')};
        --tab-inactive-bg: #{get('base04')};
        --tab-hover-bg: #{get('base06')};
        --tab-text-color: #{get('base07')};

        --urlbar-bg: #{get('base02')};
        --urlbar-text: #{get('base07')};
        --autocomplete-bg: #{get('base00')};
        --autocomplete-text: #{get('base07')};

        --sidebar-bg: #{get('base00')};
        --context-bg: #{get('base01')};
        --context-text: #{get('base07')};

        --button-hover-bg: #{get('base06')};
        --button-active-bg: #{get('base03')};
        --close-button-fill: #{get('base07')};

        --menubar-bgcolor: #{get('base00')};
        --menubar-text-color: #{get('base07')};
        --popup-bgcolor: #{get('base01')};
        --popup-text-color: #{get('base07')};
        --highlight-bgcolor: #{get('base02')};
        --highlight-text-color: #{get('base07')};
        --disabled-text-color: #{get('base03')};
    }}

    #navigator-toolbox {{
        background-color: var(--toolbar-bgcolor) !important;
        color: var(--tab-text-color) !important;
    }}

    .tabbrowser-tab[selected="true"] .tab-background {{
        background-color: var(--tab-selected-bg) !important;
    }}

    .tabbrowser-tab:not([selected="true"]) .tab-background {{
        background-color: var(--tab-inactive-bg) !important;
    }}

    .tabbrowser-tab:hover .tab-background {{
        background-color: var(--tab-hover-bg) !important;
    }}

    .tab-label {{
        color: var(--tab-text-color) !important;
    }}

    .tab-close-button {{
        fill: var(--close-button-fill) !important;
    }}

    #urlbar {{
        background-color: var(--urlbar-bg) !important;
        color: var(--urlbar-text) !important;
    }}

    #urlbar .autocomplete-rich-result {{
        background-color: var(--autocomplete-bg) !important;
        color: var(--autocomplete-text) !important;
    }}

    #sidebar-box {{
        background-color: var(--sidebar-bg) !important;
        color: var(--tab-text-color) !important;
    }}

    menupopup, popup {{
        background-color: var(--context-bg) !important;
        color: var(--context-text) !important;
    }}

    toolbarbutton {{
        background: transparent !important;
        color: var(--tab-text-color) !important;
    }}

    toolbarbutton:hover {{
        background-color: var(--button-hover-bg) !important;
    }}

    toolbarbutton:active {{
        background-color: var(--button-active-bg) !important;
    }}

    .findbar {{
        background-color: var(--toolbar-bgcolor) !important;
        color: var(--tab-text-color) !important;
    }}

    #PersonalToolbar {{
        background-color: var(--toolbar-bgcolor) !important;
        color: var(--tab-text-color) !important;
    }}

    #navigator-toolbox::after,
    .tabbrowser-tab::after {{
        border-color: var(--chrome-content-separator-color) !important;
    }}

    scrollbar {{
        -moz-appearance: none !important;
        background-color: var(--toolbar-bgcolor) !important;
    }}

    scrollbar thumb {{
        background-color: var(--tab-hover-bg) !important;
    }}

    scrollbar thumb:hover {{
        background-color: var(--tab-selected-bg) !important;
    }}
    """.strip()

    userchrome_path.write_text(css)
    print(f"🎨 Firefox theme written to {userchrome_path}")

def restart():
    print("🔁 Restarting Firefox...")
    subprocess.run(["pkill", "firefox"], check=False)
    time.sleep(1)
    subprocess.Popen(["firefox"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
