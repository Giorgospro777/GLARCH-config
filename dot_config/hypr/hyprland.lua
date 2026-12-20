
-- ==========================================
-- HYPRLAND CONFIG - ARCH LINUX
-- ==========================================

------------------
-- MONITOR
------------------

hl.monitor({
    output = "",
    mode = "1920x1080@144",
    position = "auto",
    scale = 1,
})

------------------
-- APPLICATIONS
------------------

local terminal = "ghostty"
local fileManager = "dolphin"
local menu = "wofi --show drun"
local mainMod = "SUPER"

------------------
-- AUTOSTART
------------------

hl.on("hyprland.start", function()
    hl.exec_cmd("setsid waybar >/tmp/waybar.log 2>&1 < /dev/null &")
    hl.exec_cmd("dunst")
    hl.exec_cmd("nm-applet --indicator")
    hl.exec_cmd("systemctl --user start hyprpolkitagent")
    hl.exec_cmd("setsid hyprpaper >/tmp/hyprpaper.log 2>&1 < /dev/null &")

    -- Clipboard history
    hl.exec_cmd(
        "wl-paste --type text --watch cliphist store"
    )

    --Hypershell
    hl.exec_cmd("setsid hyprshell run >/tmp/hyprshell.log 2>&1 < /dev/null &")
end)

------------------
-- ENVIRONMENT
------------------

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

------------------
-- GENERAL SETTINGS
------------------

hl.config({
    general = {
        gaps_in = 5,
        gaps_out = 10,
        border_size = 2,

        col = {
            active_border = "rgba(cba6f7ee)",
            inactive_border = "rgba(45475aee)",
        },

        resize_on_border = false,
        allow_tearing = false,
        layout = "dwindle",
    },

    decoration = {
        rounding = 10,
        rounding_power = 2,

        active_opacity = 1.0,
        inactive_opacity = 0.90,

        shadow = {
            enabled = true,
            range = 4,
            render_power = 3,
            color = 0xee1a1a1a,
        },

        blur = {
            enabled = true,
            size = 3,
            passes = 1,
            vibrancy = 0.1696,
        },
    },

    animations = {
        enabled = true,
    },

    input = {
        kb_layout = "us",
        follow_mouse = 1,
        sensitivity = 0,

        touchpad = {
            natural_scroll = true,
        },
    },

    dwindle = {
        preserve_split = true,
    },

    master = {
        new_status = "master",
    },

    misc = {
        force_default_wallpaper = -1,
        disable_hyprland_logo = false,
    },

    layers = {
        allow_new_top_layers_over_existing_fullscreen = true,
    },
})

------------------
-- ANIMATION CURVES
------------------

hl.curve("easeOutQuint", {
    type = "bezier",
    points = {{0.23, 1}, {0.32, 1}}
})

hl.curve("easeInOutCubic", {
    type = "bezier",
    points = {{0.65, 0.05}, {0.36, 1}}
})

hl.curve("linear", {
    type = "bezier",
    points = {{0, 0}, {1, 1}}
})

hl.curve("almostLinear", {
    type = "bezier",
    points = {{0.5, 0.5}, {0.75, 1}}
})

hl.curve("quick", {
    type = "bezier",
    points = {{0.15, 0}, {0.1, 1}}
})

hl.curve("easy", {
    type = "spring",
    mass = 1,
    stiffness = 238.1191,
    damping = 24.21279333,
})

------------------
-- ANIMATIONS
------------------

hl.animation({leaf = "global", enabled = true, speed = 10, bezier = "default"})
hl.animation({leaf = "border", enabled = true, speed = 5.39, bezier = "easeOutQuint"})
hl.animation({leaf = "windows", enabled = true, speed = 4.79, spring = "easy"})
hl.animation({leaf = "windowsIn", enabled = true, speed = 4.1, spring = "easy", style = "popin 87%"})
hl.animation({leaf = "windowsOut", enabled = true, speed = 1.49, bezier = "linear", style = "popin 87%"})
hl.animation({leaf = "fadeIn", enabled = true, speed = 1.73, bezier = "almostLinear"})
hl.animation({leaf = "fadeOut", enabled = true, speed = 1.46, bezier = "almostLinear"})
hl.animation({leaf = "fade", enabled = true, speed = 3.03, bezier = "quick"})
hl.animation({leaf = "layers", enabled = true, speed = 3.81, bezier = "easeOutQuint"})
hl.animation({leaf = "layersIn", enabled = true, speed = 4, bezier = "easeOutQuint", style = "fade"})
hl.animation({leaf = "layersOut", enabled = true, speed = 1.5, bezier = "linear", style = "fade"})
hl.animation({leaf = "fadeLayersIn", enabled = true, speed = 1.79, bezier = "almostLinear"})
hl.animation({leaf = "fadeLayersOut", enabled = true, speed = 1.39, bezier = "almostLinear"})
hl.animation({leaf = "workspaces", enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade"})
hl.animation({leaf = "workspacesIn", enabled = true, speed = 1.21, bezier = "almostLinear", style = "fade"})
hl.animation({leaf = "workspacesOut", enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade"})
hl.animation({leaf = "zoomFactor", enabled = true, speed = 7, bezier = "quick"})

------------------
-- GESTURES
------------------

hl.gesture({
    fingers = 3,
    direction = "horizontal",
    action = "workspace",
})

------------------
-- KEYBINDINGS
------------------

-- Application launcher
hl.bind("SUPER + SPACE",
    hl.dsp.exec_cmd("wofi --show drun"))

-- Fullscreen toggle
hl.bind("SUPER + F",
    hl.dsp.window.fullscreen())

-- Clipboard history
hl.bind("SUPER + V",
    hl.dsp.exec_cmd(
        "cliphist list | wofi --dmenu | cliphist decode | wl-copy"
    ))

-- Burp
hl.bind("SUPER + A",
    hl.dsp.exec_cmd("/home/giorgospro/.local/bin/burp"))

--Discord
hl.bind("SUPER + D",
	hl.dsp.exec_cmd("discord"))

-- Terminal
hl.bind("SUPER + RETURN",
    hl.dsp.exec_cmd(terminal))

-- Chrome
hl.bind("SUPER + B",
    hl.dsp.exec_cmd("google-chrome-stable"))

-- File manager
hl.bind("SUPER + E",
    hl.dsp.exec_cmd(fileManager))

-- SUPER + SHIFT + X: kill focused window
hl.bind("SUPER + SHIFT + X",
    hl.dsp.exec_cmd('hyprctl kill'))

-- Close window
hl.bind("SUPER + C",
    hl.dsp.window.close())
hl.bind("ALT + F4",
    hl.dsp.window.close())

-- Shutdown system
hl.bind("ALT + F1",
    hl.dsp.exec_cmd("systemctl poweroff"))

-- Floating toggle
hl.bind("SUPER + R",
    hl.dsp.window.float({action = "toggle"}))

-- Dwindle split
hl.bind("SUPER + J",
    hl.dsp.layout("togglesplit"))

--Lock Screen
hl.bind("SUPER + L",
   hl.dsp.exec_cmd("hyprlock"))

------------------
-- SWAP WINDOWS
------------------

hl.bind("SUPER + SHIFT + RIGHT",
    hl.dsp.window.swap({direction = "right"}))

hl.bind("SUPER + SHIFT + LEFT",
    hl.dsp.window.swap({direction = "left"}))

hl.bind("SUPER + SHIFT + UP",
    hl.dsp.window.swap({direction = "up"}))

hl.bind("SUPER + SHIFT + DOWN",
    hl.dsp.window.swap({direction = "down"}))

------------------
-- WINDOW FOCUS
------------------

hl.bind("SUPER + LEFT",
    hl.dsp.focus({direction = "left"}))

hl.bind("SUPER + RIGHT",
    hl.dsp.focus({direction = "right"}))

hl.bind("SUPER + UP",
    hl.dsp.focus({direction = "up"}))

hl.bind("SUPER + DOWN",
    hl.dsp.focus({direction = "down"}))

------------------
-- WORKSPACES
------------------

for i = 1, 10 do
    local key = i % 10

    hl.bind("SUPER + " .. key,
        hl.dsp.focus({workspace = i}))

    hl.bind("SUPER + SHIFT + " .. key,
        hl.dsp.window.move({workspace = i}))
end

-- Special workspace
hl.bind("SUPER + Q",
    hl.dsp.workspace.toggle_special("magic"))

hl.bind("SUPER + SHIFT + Q",
    hl.dsp.window.move({workspace = "special:magic"}))

-- Workspace scrolling
hl.bind("SUPER + mouse_down",
    hl.dsp.focus({workspace = "e+1"}))

hl.bind("SUPER + mouse_up",
    hl.dsp.focus({workspace = "e-1"}))

------------------
-- MOUSE
------------------

hl.bind("SUPER + mouse:272",
    hl.dsp.window.drag(),
    {mouse = true})

hl.bind("SUPER + mouse:273",
    hl.dsp.window.resize(),
    {mouse = true})

------------------
-- SCREENSHOT
------------------

--Flameshot
hl.bind("SUPER + SHIFT + S",
   hl.dsp.exec_cmd("flameshot gui"))

------------------
-- VOLUME
------------------

hl.bind("XF86AudioRaiseVolume",
    hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"),
    {locked = true, repeating = true})

hl.bind("XF86AudioLowerVolume",
    hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),
    {locked = true, repeating = true})

hl.bind("XF86AudioMute",
    hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),
    {locked = true, repeating = true})

hl.bind("XF86AudioMicMute",
    hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),
    {locked = true, repeating = true})

------------------
-- BRIGHTNESS
------------------

hl.bind("XF86MonBrightnessUp",
    hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"),
    {locked = true, repeating = true})

hl.bind("XF86MonBrightnessDown",
    hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"),
    {locked = true, repeating = true})

------------------
-- MEDIA
------------------

hl.bind("XF86AudioNext",
    hl.dsp.exec_cmd("playerctl next"),
    {locked = true})

hl.bind("XF86AudioPause",
    hl.dsp.exec_cmd("playerctl play-pause"),
    {locked = true})

hl.bind("XF86AudioPlay",
    hl.dsp.exec_cmd("playerctl play-pause"),
    {locked = true})

hl.bind("XF86AudioPrev",
    hl.dsp.exec_cmd("playerctl previous"),
    {locked = true})

------------------
-- WINDOW RULES
------------------

hl.window_rule({
    name = "suppress-maximize-events",
    match = {class = ".*"},
    suppress_event = "maximize",
})

hl.window_rule({
    name = "fix-xwayland-drags",
    match = {
        class = "^$",
        title = "^$",
        xwayland = true,
        float = true,
        fullscreen = false,
        pin = false,
    },
    no_focus = true,
})

hl.window_rule({
    name = "move-hyprland-run",
    match = {class = "hyprland-run"},
    move = "20 monitor_h-120",
    float = true,
})
