
-- ~/.config/hypr/hyprland.lua
-- Migrated from the supplied hyprland.conf for Hyprland 0.55+.

------------------------------------------------------------
-- MONITORS
------------------------------------------------------------

hl.monitor({
    output = "HDMI-A-1",
    mode = "preferred",
    position = "0x0",
    scale = 1.2,
    mirror = "eDP-1",
})

hl.monitor({
    output = "eDP-1",
    mode = "preferred",
    position = "0x0",
    scale = 1,
})

------------------------------------------------------------
-- PROGRAMS
------------------------------------------------------------

local terminal = "kitty"
local fileManager = "dolphin"
local menu = "wofi --show drun"

local mainMod = "SUPER"

------------------------------------------------------------
-- AUTOSTART
------------------------------------------------------------

-- Start the status bar and wallpaper service.
hl.on("hyprland.start", function()
    hl.exec_cmd("waybar & hyprpaper")
    hl.exec_cmd("hyprlock")
    hl.exec_cmd("hypridle")

    -- For TeXstudio to work:
    hl.exec_cmd("xhost +SI:localuser:root")

    -- Clipboard history:
    hl.exec_cmd("wl-paste -t text --watch clipman store --no-persist")
end)

------------------------------------------------------------
-- ENVIRONMENT VARIABLES
------------------------------------------------------------

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

------------------------------------------------------------
-- GENERAL, DECORATION, MASTER, AND MISC SETTINGS
------------------------------------------------------------

hl.config({
    general = {
        gaps_in = 4,
        gaps_out = 10,
        border_size = 2,

        col = {
            active_border = {
                colors = {
                    "rgba(ebdbb2ff)",
                    "rgba(ebdbb2ff)",
                },
                angle = 45,
            },
            inactive_border = "rgba(595959aa)",
        },

        resize_on_border = false,
        allow_tearing = false,
        layout = "dwindle",
    },

    decoration = {
        rounding = 7,
        rounding_power = 2,

        active_opacity = 1.0,
        inactive_opacity = 1.0,

        shadow = {
            enabled = true,
            range = 4,
            render_power = 3,
            color = "rgba(1a1a1aee)",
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

    master = {
        new_status = "master",
    },

    misc = {
        force_default_wallpaper = 0,
        disable_hyprland_logo = true,
    },

    input = {
        kb_layout = "us",
        kb_variant = "",
        kb_model = "",
        kb_options = "",
        kb_rules = "",

        follow_mouse = 1,
        sensitivity = 0,

        touchpad = {
            natural_scroll = false,
        },
    },
})

------------------------------------------------------------
-- ANIMATION CURVES
------------------------------------------------------------

hl.curve("easeOutQuint", {
    type = "bezier",
    points = {
        { 0.23, 1 },
        { 0.32, 1 },
    },
})

hl.curve("easeInOutCubic", {
    type = "bezier",
    points = {
        { 0.65, 0.05 },
        { 0.36, 1 },
    },
})

hl.curve("linear", {
    type = "bezier",
    points = {
        { 0, 0 },
        { 1, 1 },
    },
})

hl.curve("almostLinear", {
    type = "bezier",
    points = {
        { 0.5, 0.5 },
        { 0.75, 1.0 },
    },
})

hl.curve("quick", {
    type = "bezier",
    points = {
        { 0.15, 0 },
        { 0.1, 1 },
    },
})

------------------------------------------------------------
-- ANIMATIONS
------------------------------------------------------------

hl.animation({
    leaf = "global",
    enabled = true,
    speed = 10,
    bezier = "default",
})

hl.animation({
    leaf = "border",
    enabled = true,
    speed = 5.39,
    bezier = "easeOutQuint",
})

hl.animation({
    leaf = "windows",
    enabled = true,
    speed = 4.79,
    bezier = "easeOutQuint",
})

hl.animation({
    leaf = "windowsIn",
    enabled = true,
    speed = 4.1,
    bezier = "easeOutQuint",
    style = "popin 87%",
})

hl.animation({
    leaf = "windowsOut",
    enabled = true,
    speed = 1.49,
    bezier = "linear",
    style = "popin 87%",
})

hl.animation({
    leaf = "fadeIn",
    enabled = true,
    speed = 1.73,
    bezier = "almostLinear",
})

hl.animation({
    leaf = "fadeOut",
    enabled = true,
    speed = 1.46,
    bezier = "almostLinear",
})

hl.animation({
    leaf = "fade",
    enabled = true,
    speed = 3.03,
    bezier = "quick",
})

hl.animation({
    leaf = "layers",
    enabled = true,
    speed = 3.81,
    bezier = "easeOutQuint",
})

hl.animation({
    leaf = "layersIn",
    enabled = true,
    speed = 4,
    bezier = "easeOutQuint",
    style = "fade",
})

hl.animation({
    leaf = "layersOut",
    enabled = true,
    speed = 1.5,
    bezier = "linear",
    style = "fade",
})

hl.animation({
    leaf = "fadeLayersIn",
    enabled = true,
    speed = 1.79,
    bezier = "almostLinear",
})

hl.animation({
    leaf = "fadeLayersOut",
    enabled = true,
    speed = 1.39,
    bezier = "almostLinear",
})

hl.animation({
    leaf = "workspaces",
    enabled = true,
    speed = 1.94,
    bezier = "almostLinear",
    style = "fade",
})

hl.animation({
    leaf = "workspacesIn",
    enabled = true,
    speed = 1.21,
    bezier = "almostLinear",
    style = "fade",
})

hl.animation({
    leaf = "workspacesOut",
    enabled = true,
    speed = 1.94,
    bezier = "almostLinear",
    style = "fade",
})

------------------------------------------------------------
-- KEYBINDINGS: APPLICATIONS AND WINDOW MANAGEMENT
------------------------------------------------------------

hl.bind(mainMod .. " + Q",
    hl.dsp.exec_cmd(terminal))

hl.bind(mainMod .. " + C",
    hl.dsp.window.close())

-- hl.bind(mainMod .. " + M",
--     hl.dsp.exit())

-- hl.bind(mainMod .. " + E",
--     hl.dsp.exec_cmd(fileManager))

hl.bind(mainMod .. " + V",
    hl.dsp.window.float({ action = "toggle" }))

hl.bind(mainMod .. " + SPACE",
    hl.dsp.exec_cmd(menu))

hl.bind(mainMod .. " + P",
    hl.dsp.window.pseudo())

-- Screenshot: using SUPER + SHIFT + PRINT because
-- shiftMod was not defined in the original config.
hl.bind("SUPER + SHIFT + PRINT",
    hl.dsp.exec_cmd("hyprshot -m region"))

------------------------------------------------------------
-- KEYBINDINGS: FOCUS
------------------------------------------------------------

hl.bind(mainMod .. " + H",
    hl.dsp.focus({ direction = "left" }))

hl.bind(mainMod .. " + J",
    hl.dsp.focus({ direction = "down" }))

hl.bind(mainMod .. " + K",
    hl.dsp.focus({ direction = "up" }))

hl.bind(mainMod .. " + L",
    hl.dsp.focus({ direction = "right" }))

------------------------------------------------------------
-- KEYBINDINGS: WORKSPACES
------------------------------------------------------------

for i = 1, 10 do
    local key = i % 10

    hl.bind(mainMod .. " + " .. key,
        hl.dsp.focus({ workspace = i }))

    hl.bind(mainMod .. " + SHIFT + " .. key,
        hl.dsp.window.move({ workspace = i }))
end

-- Special workspace (scratchpad).
-- SUPER + S is reserved for the scratchpad here.
-- hl.bind(mainMod .. " + S",
--     hl.dsp.workspace.toggle_special("magic"))
--
-- hl.bind(mainMod .. " + SHIFT + S",
--     hl.dsp.window.move({ workspace = "special:magic" }))

-- -- Scroll through workspaces.
-- hl.bind(mainMod .. " + mouse_down",
--     hl.dsp.focus({ workspace = "e+1" }))
--
-- hl.bind(mainMod .. " + mouse_up",
--     hl.dsp.focus({ workspace = "e-1" }))

------------------------------------------------------------
-- KEYBINDINGS: MOUSE
------------------------------------------------------------

hl.bind(mainMod .. " + mouse:272",
    hl.dsp.window.drag(),
    { mouse = true })

hl.bind(mainMod .. " + mouse:273",
    hl.dsp.window.resize(),
    { mouse = true })

------------------------------------------------------------
-- KEYBINDINGS: VOLUME AND BRIGHTNESS
------------------------------------------------------------

hl.bind("XF86AudioRaiseVolume",
    hl.dsp.exec_cmd(
        "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"
    ),
    { locked = true, repeating = true })

hl.bind("XF86AudioLowerVolume",
    hl.dsp.exec_cmd(
        "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"
    ),
    { locked = true, repeating = true })

hl.bind("XF86AudioMute",
    hl.dsp.exec_cmd(
        "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"
    ),
    { locked = true, repeating = true })

hl.bind("XF86AudioMicMute",
    hl.dsp.exec_cmd(
        "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"
    ),
    { locked = true, repeating = true })

hl.bind("XF86MonBrightnessUp",
    hl.dsp.exec_cmd("brightnessctl s 10%+"),
    { locked = true, repeating = true })

hl.bind("XF86MonBrightnessDown",
    hl.dsp.exec_cmd("brightnessctl s 10%-"),
    { locked = true, repeating = true })

------------------------------------------------------------
-- KEYBINDINGS: MEDIA PLAYER
------------------------------------------------------------

hl.bind("XF86AudioNext",
    hl.dsp.exec_cmd("playerctl next"),
    { locked = true })

hl.bind("XF86AudioPause",
    hl.dsp.exec_cmd("playerctl play-pause"),
    { locked = true })

hl.bind("XF86AudioPlay",
    hl.dsp.exec_cmd("playerctl play-pause"),
    { locked = true })

hl.bind("XF86AudioPrev",
    hl.dsp.exec_cmd("playerctl previous"),
    { locked = true })

------------------------------------------------------------
-- WINDOW RULES
------------------------------------------------------------

hl.window_rule({
    name = "asteroids-tile",
    match = {
        class = "(?i)^asteroids$",
    },
    tile = true,
})

hl.window_rule({
    name = "aseprite-tile",
    match = {
        class = "(?i)^aseprite$",
    },
    tile = true,
})

hl.window_rule({
    name = "diablo-2-tile",
    match = {
        title = "(?i)^Diablo 2$",
    },
    tile = true,
})

hl.window_rule({
    name = "pip-hyphen-float",
    match = {
        title = "(?i)^Picture-in-Picture$",
    },
    float = true,
})

hl.window_rule({
    name = "pip-hyphen-pin",
    match = {
        title = "(?i)^Picture-in-Picture$",
    },
    pin = true,
})

hl.window_rule({
    name = "pip-space-float",
    match = {
        title = "(?i)^Picture in picture$",
    },
    float = true,
})

hl.window_rule({
    name = "pip-space-pin",
    match = {
        title = "(?i)^Picture in picture$",
    },
    pin = true,
})

