from pathlib import Path
import yaml

def apply(base16_colors: dict, host_dotfiles_dir: Path):
    rofi_config_dir = host_dotfiles_dir / "rofi"
    rofi_config_dir.mkdir(parents=True, exist_ok=True)

    # Write config.rasi
    theme_rasi = rofi_config_dir / "custom.rasi"
    with open(theme_rasi, "w") as f:
        f.write(f"""
* {{
    bg: #{base16_colors['base00']};
    hv: #{base16_colors['base0D']};
    primary: #{base16_colors['base05']};
    ug: #{base16_colors['base01']};
    font: "Monospace 11";
    background-color: @bg;
    border: 0px;
    kl: #{base16_colors['base0D']};
    black: #{base16_colors['base00']};
    transparent: rgba(46,52,64,0);
}}

window {{
    width: 40%;
    orientation: horizontal;
    location: center;
    anchor: center;
    transparency: "screenshot";
    border-color: @transparent;   
    border: 0px;
    fullscreen: false;
    border-radius: 6px;
    spacing: 0;
    children: [ mainbox ];
}}

mainbox {{
    spacing: 0;
    children: [ inputbar, message, listview ];
}}

inputbar {{
    color: @kl;
    padding: 11px;
    border: 3px 3px 2px 3px;
    border-color: @primary;
    border-radius: 6px 6px 0px 0px;
}}

message {{
    padding: 0;
    border-color: @primary;
    border: 0px 1px 1px 1px;
}}

entry, prompt, case-indicator {{
    text-font: inherit;
    text-color: inherit;
}}

entry {{
    cursor: pointer;
}}

prompt {{
    margin: 0px 5px 0px 0px;
}}

listview {{
    layout: vertical;
    padding: 8px;
    lines: 7;
    columns: 1;
    border: 0px 3px 3px 3px; 
    border-radius: 0px 0px 6px 6px;
    border-color: @primary;
    dynamic: false;
}}

element {{
    padding: 2px;
    vertical-align: 1;
    color: @kl;
    font: inherit;
}}

element-text {{
    background-color: inherit;
    text-color: inherit;
    vertical-align: 0.5;
}}

element selected.normal {{
    color: @black;
    background-color: @hv;
}}

element normal active {{
    background-color: @hv;
    color: @black;
}}

element-icon {{
    background-color: inherit;
    text-color: inherit;
    size: 2.5em;
}}

element normal urgent {{
    background-color: @primary;
}}

element selected active {{
    background: @hv;
    foreground: @bg;
}}

button {{
    padding: 6px;
    color: @primary;
    horizonatal-align: 0.5;
    border: 2px 0px 2px 2px;
    border-radius: 4px 0px 0px 4px;
    border-color: @primary;
}}

button selected normal {{
    border: 2px 0px 2px 2px;
    border-color: @primary;
}}
""")

    # Write rofi config
    config_file = rofi_config_dir / "config.rasi"
    with open(config_file, "w") as f:
        f.write("""
configuration {
    modi: ["drun", "window", "run"];
    icon-theme: "Papirus-Dark";
    show-icons: true;
    terminal: "alacritty";
    drun-display-format: "{icon} {name}";
    location: 0;
    disable-history: false;
    sidebar-mode: false;
    display-drun: " ";
    display-run: " ";
    display-window: " ";

    kb-row-up: "Up,Control+k";
    kb-row-left: "Left,Control+h";
    kb-row-right: "Right,Control+l";
    kb-row-down: "Down,Control+j";

    kb-accept-entry: "Control+z,Control+y,Return,KP_Enter";
    kb-remove-to-eol: "";
    kb-move-char-back: "Control+b";
    kb-remove-char-back: "BackSpace";
    kb-move-char-forward: "Control+f";
    kb-mode-complete: "Control+o";
}
@theme "custom.rasi"
""")

    print("✅ Rofi theme updated at ", host_dotfiles_dir)