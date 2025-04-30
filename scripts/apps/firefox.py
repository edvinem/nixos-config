from pathlib import Path
import subprocess
import time

def apply(colors: dict, host_dotfiles: Path):
    default_dir = Path.home() / "nixos-config/dotfiles/firefox/default/chrome"
    chrome_dir = host_dotfiles / "firefox/default/chrome"
    
    firefox_chrome_dir = chrome_dir if chrome_dir.exists() else default_dir
    firefox_chrome_dir.mkdir(parents=True, exist_ok=True)
    userchrome_path = firefox_chrome_dir / "userChrome.css"

    css = f"""
    :root {{
        --toolbar-bgcolor: #{colors['base00']};
        --lwt-accent-color: #{colors['base05']};
        --lwt-text-color: #{colors['base07']};
        --chrome-content-separator-color: #{colors['base07']};
        --tab-selected-bg: #{colors['base05']};
        --tab-inactive-bg: #{colors['base04']};
        --tab-hover-bg: #{colors['base06']};
        --urlbar-bg: #{colors['base02']};
        --sidebar-bg: #{colors['base00']};
        --context-bg: #{colors['base01']};
        --button-hover-bg: #{colors['base06']};
        --button-active-bg: #{colors['base03']};
        --close-button-fill: #{colors['base07']};
    }}
    """.strip()

    userchrome_path.write_text(css)
    print(f"🎨 Firefox theme written to {userchrome_path}")

def restart():
    subprocess.run(["pkill", "firefox"], check=False)
    time.sleep(1)
    subprocess.Popen(["firefox"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
