-- Shared Hyprland config (Lua, Hyprland >= 0.57).
-- Ported from hyprland.conf + keybinds.conf, which Hyprland no longer reads.
-- On hosts with desktop.hyprQol, home/desktop/hypr-qol.nix appends the monitor
-- file and the QoL layer after this one, so later settings win.

local terminal = "kitty"
local browser  = "firefox"
local explorer = "dolphin"
local editor   = "code"

hl.config({
    debug = { disable_logs = false },

    general = {
        gaps_in          = 5,
        gaps_out         = 10,
        gaps_workspaces  = 0,
        border_size      = 1,
        resize_on_border = true,
        layout           = "dwindle",
    },

    cursor = { no_hardware_cursors = true },

    input = {
        kb_layout                   = "se",
        repeat_rate                 = 50,
        repeat_delay                = 300,
        numlock_by_default          = true,
        left_handed                 = false,
        follow_mouse                = 1,
        float_switch_override_focus = 0,
        touchpad = {
            disable_while_typing    = true,
            natural_scroll          = true,
            clickfinger_behavior    = false,
            middle_button_emulation = true,
            tap_to_click            = true,
            drag_lock               = 0,
        },
    },

    dwindle = {
        preserve_split = true,
    },

    master = {
        new_on_top = true,
        mfact      = 0.5,
    },

    misc = {
        disable_hyprland_logo    = true,
        disable_splash_rendering = true,
        mouse_move_enables_dpms  = true,
        enable_swallow           = true,
        swallow_regex            = "^(kitty)$",
        focus_on_activate        = false,
    },

    decoration = {
        rounding = 4,
        blur = {
            enabled           = true,
            size              = 1,
            passes            = 4,
            new_optimizations = true,
            ignore_opacity    = true,
            xray              = false,
        },
    },

    animations = { enabled = true },

    gestures = {
        workspace_swipe_distance           = 500,
        workspace_swipe_invert             = true,
        workspace_swipe_min_speed_to_force = 30,
        workspace_swipe_cancel_ratio       = 0.5,
        workspace_swipe_create_new         = true,
        workspace_swipe_forever            = true,
    },

    binds = {
        workspace_back_and_forth = true,
        allow_workspace_cycles   = true,
        pass_mouse_when_bound    = false,
    },

    xwayland = { force_zero_scaling = true },
})

-- Special workspaces: large outer gaps, so windows cover about 80% of the screen
-- (replaces the deprecated dwindle.special_scale_factor)
hl.workspace_rule({
    workspace = "s[true]",
    gaps_out  = { top = 120, right = 220, bottom = 120, left = 220 },
})

-- ANIMATIONS
hl.curve("wind",   { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.05 } } })
hl.curve("winIn",  { type = "bezier", points = { { 0.1, 1.1 },  { 0.1, 1.1 } } })
hl.curve("winOut", { type = "bezier", points = { { 0.3, -0.3 }, { 0, 1 } } })
hl.curve("liner",  { type = "bezier", points = { { 1, 1 },      { 1, 1 } } })

hl.animation({ leaf = "windows",     enabled = true, speed = 3,  bezier = "wind",   style = "slide" })
hl.animation({ leaf = "windowsIn",   enabled = true, speed = 3,  bezier = "winIn",  style = "slide" })
hl.animation({ leaf = "windowsOut",  enabled = true, speed = 3,  bezier = "winOut", style = "slide" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 3,  bezier = "wind",   style = "slide" })
hl.animation({ leaf = "border",      enabled = true, speed = 1,  bezier = "liner" })
hl.animation({ leaf = "borderangle", enabled = true, speed = 10, bezier = "liner",  style = "loop" })
hl.animation({ leaf = "fade",        enabled = true, speed = 5,  bezier = "default" })
hl.animation({ leaf = "workspaces",  enabled = true, speed = 3,  bezier = "wind" })

-- KEYBINDS
local exec = hl.dsp.exec_cmd

-- Close / fullscreen
hl.bind("SUPER + BackSpace", hl.dsp.window.close())
hl.bind("ALT + Return",      hl.dsp.window.fullscreen())

-- Session
hl.bind("SUPER + Space",  exec("pgrep rofi && pkill rofi || rofi --monitor -1 -show drun"))
hl.bind("SUPER + Delete", hl.dsp.exit())
hl.bind("CTRL + Escape",  exec("systemctl --user is-active -q waybar && systemctl --user stop waybar || systemctl --user start waybar"))

-- Apps
hl.bind("SUPER + Return", exec(terminal))
hl.bind("SUPER + F",      exec(browser))
hl.bind("SUPER + E",      exec(explorer))
hl.bind("SUPER + P",      exec("spotify"))
hl.bind("SUPER + S",      exec("pavucontrol"))
hl.bind("SUPER + V",      exec("vlc"))
hl.bind("SUPER + C",      exec(editor))
hl.bind("SUPER + SHIFT + S", exec([[grim -g "$(slurp)" - | swappy -f -]]))

-- Focus, resize (SUPER SHIFT) and move (SUPER SHIFT CTRL) with the arrow keys
local arrows = {
    { key = "Left",  dir = "left",  x = -30, y = 0 },
    { key = "Right", dir = "right", x = 30,  y = 0 },
    { key = "Up",    dir = "up",    x = 0,   y = -30 },
    { key = "Down",  dir = "down",  x = 0,   y = 30 },
}
for _, a in ipairs(arrows) do
    hl.bind("SUPER + " .. a.key, hl.dsp.focus({ direction = a.dir }))
    hl.bind("SUPER + SHIFT + " .. a.key, hl.dsp.window.resize({ x = a.x, y = a.y, relative = true }), { repeating = true })
    hl.bind("SUPER + SHIFT + CTRL + " .. a.key, hl.dsp.window.move({ direction = a.dir }))
end
hl.bind("ALT + Tab", hl.dsp.focus({ direction = "down" }))

-- Workspaces: go to / move window to / move window silently
for i = 1, 10 do
    local key = tostring(i % 10)
    hl.bind("SUPER + " .. key,         hl.dsp.focus({ workspace = i }))
    hl.bind("SUPER + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
    hl.bind("SUPER + ALT + " .. key,   hl.dsp.window.move({ workspace = i, follow = false }))
end
hl.bind("SUPER + CTRL + Right", hl.dsp.focus({ workspace = "r+1" }))
hl.bind("SUPER + CTRL + Left",  hl.dsp.focus({ workspace = "r-1" }))
hl.bind("SUPER + CTRL + Down",  hl.dsp.focus({ workspace = "empty" }))
hl.bind("SUPER + CTRL + ALT + Right", hl.dsp.window.move({ workspace = "r+1" }))
hl.bind("SUPER + CTRL + ALT + Left",  hl.dsp.window.move({ workspace = "r-1" }))
hl.bind("SUPER + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind("SUPER + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

-- Mouse move / resize
hl.bind("SUPER + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind("SUPER + mouse:273", hl.dsp.window.resize(), { mouse = true })

hl.bind("SUPER + J", hl.dsp.layout("togglesplit"))
hl.bind("switch:on:Lid Switch", exec("systemctl suspend"), { locked = true })
