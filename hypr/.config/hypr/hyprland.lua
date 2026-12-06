-- Hyprland config, shared by every host. Wayland counterpart of the bspwm session:
-- key binds follow ~/.config/sxhkd/sxhkdrc, looks follow bspwmrc + picom.conf.
-- Machine specifics (monitors, keyboard, GPU env, extra autostart) live in
-- hosts/<hostname>.lua, loaded at the end. A host file can also replace the
-- shared key binds, window rules and autostart through the globals
-- SHARED_BINDS, SHARED_RULES and AUTOSTART (barleduc does, to keep its own setup).
-- API reference: /usr/share/hypr/stubs/hl.meta.lua, https://wiki.hypr.land

local home = os.getenv("HOME")
local bin = home .. "/bin/"

local function read_hostname()
    local f = io.open("/etc/hostname")
    if not f then return "" end
    local name = f:read("*l") or ""
    f:close()
    return name
end
local host = read_hostname()

--------------------
---- ENVIRONMENT ---
--------------------
-- GDM doesn't source ~/.xprofile for Wayland sessions, so set what it did here.

hl.env("PATH", bin:sub(1, -2) .. ":" .. home .. "/.local/bin:" .. (os.getenv("PATH") or ""))
hl.env("HOST", host)
hl.env("SSH_AUTH_SOCK", (os.getenv("XDG_RUNTIME_DIR") or "") .. "/ssh-agent.socket", true)
hl.env("_JAVA_AWT_WM_NONREPARENTING", "1") -- java apps misbehave with non-reparenting WMs
hl.env("XCURSOR_SIZE", "64")
hl.env("HYPRCURSOR_SIZE", "64")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto") -- native Wayland for Electron apps
hl.env("QT_QPA_PLATFORM", "wayland;xcb")

------------------
---- SETTINGS ----
------------------

-- Rose Pine Moon, same colors as bspwmrc and polybar
local foam   = "rgb(9ccfd8)"
local subtle = "rgb(908caa)"

hl.config({
    general = {
        layout      = "dwindle",
        gaps_in     = 5,  -- 2 x 5 = bspwm's window_gap 10 between windows
        gaps_out    = 10,
        border_size = 5,
        col = {
            active_border   = foam,
            inactive_border = subtle,
        },
    },

    -- picom: no shadows, no rounding, no blur
    decoration = {
        rounding = 0,
        shadow = { enabled = false },
        blur   = { enabled = false },
    },

    -- new windows open right/below, like bspwm's initial_polarity second_child
    dwindle = {
        preserve_split = true,
        force_split    = 2,
    },

    input = {
        kb_layout    = "us",
        kb_options   = "caps:escape",
        repeat_delay = 180,
        repeat_rate  = 30,
        numlock_by_default = true, -- numlockx in .xprofile
        follow_mouse = 1,          -- bspwm focus_follows_pointer
    },

    misc = {
        force_default_wallpaper = 0,
        disable_hyprland_logo   = true,
        disable_splash_rendering = true,
    },

    animations = { enabled = true },
})

-- picom fades: in over ~200 ms, out over ~140 ms. Speed is in tenths of a second.
-- Windows don't slide or pop, they only fade, as under bspwm + picom.
hl.curve("linearish", { type = "bezier", points = { {0.25, 0.1}, {0.25, 1} } })
hl.animation({ leaf = "windows",    enabled = false })
hl.animation({ leaf = "layers",     enabled = false })
hl.animation({ leaf = "border",     enabled = false })
hl.animation({ leaf = "fadeIn",     enabled = true, speed = 2,   bezier = "linearish" })
hl.animation({ leaf = "fadeOut",    enabled = true, speed = 1.4, bezier = "linearish" })
hl.animation({ leaf = "workspaces", enabled = false })

-- 1-10 always exist so waybar shows them all, like polybar's bspwm module
for i = 1, 10 do
    hl.workspace_rule({ workspace = tostring(i), persistent = true })
end

------------------
---- RULES -------
------------------
-- from bspwmrc

SHARED_RULES = {}
local function rule(spec)
    SHARED_RULES[#SHARED_RULES + 1] = hl.window_rule(spec)
end

rule({ name = "gimp",       match = { class = "^(Gimp|gimp)" },          workspace = "9", float = true })
rule({ name = "chromium",   match = { class = "^(chromium|Chromium)$" }, workspace = "1" })
rule({ name = "firefox",    match = { class = "^(firefox|Firefox)$" },   workspace = "2" })
rule({ name = "discord",    match = { class = "^(discord)$" },           workspace = "10" })
rule({ name = "spotify",    match = { class = "^(Spotify|spotify)$" },   workspace = "10" })
rule({ name = "floaters",   match = { class = "^(Skype|gnome-calculator|org.gnome.Calculator|xcalc|XCalc|Gtkdialog|gtkdialog)$" }, float = true })
rule({ name = "pip",        match = { title = "^(Picture-in-Picture)$" }, float = true, pin = true })

-- conky dashboard: lives on the hidden "dashboard" workspace, Super+I shows it
-- (conky can't sit below windows on Wayland the way it did on the bspwm desktop)
rule({ name = "conky", match = { class = "^(Conky)$" },
                 workspace = "special:dashboard silent", float = true, center = true, no_initial_focus = true })

-------------------
---- KEYBINDS -----
-------------------
-- from sxhkdrc; bspwm-only ideas without a Hyprland equivalent are noted

local mod = "SUPER"
SHARED_BINDS = {}
local function bind(keys, dsp, desc, opts)
    opts = opts or {}
    opts.description = desc
    SHARED_BINDS[#SHARED_BINDS + 1] = hl.bind(keys, dsp, opts)
end
local function run(cmd) return hl.dsp.exec_cmd(cmd) end

-- session
bind(mod .. " + ALT + grave", run(bin .. "prompt_signout"), "Sign out (asks first)")
bind(mod .. " + Escape", hl.dsp.reload_config(), "Reload Hyprland config")
bind(mod .. " + semicolon", run("loginctl lock-session"), "Lock screen")
bind("CTRL + ALT + L",      run("loginctl lock-session"), "Lock screen")
bind(mod .. " + slash", run(bin .. "hypr_cheatsheet"), "Show these key binds")

-- windows
bind(mod .. " + W",         hl.dsp.window.close(), "Close window")
bind(mod .. " + SHIFT + W", hl.dsp.window.kill(),  "Kill window")

-- super + {t, shift+t, s, f}: tiled, pseudo tiled, floating, fullscreen
bind(mod .. " + T", function()
    local w = hl.get_active_window()
    if w and w.floating then hl.dispatch(hl.dsp.window.float({ action = "toggle" })) end
end, "Tile window")
bind(mod .. " + SHIFT + T", hl.dsp.window.pseudo(), "Pseudo tile window")
bind(mod .. " + S", hl.dsp.window.float({ action = "toggle" }), "Toggle floating")
bind(mod .. " + F", hl.dsp.window.fullscreen({ mode = "fullscreen" }), "Toggle fullscreen")
bind(mod .. " + CTRL + Y", hl.dsp.window.pin(), "Toggle sticky (pin)")

-- super + m: monocle, like `bspc desktop -l next`
local monocle = {}
bind(mod .. " + M", function()
    local ws = hl.get_active_workspace()
    if not (ws and ws.id) then return end
    monocle[ws.id] = not monocle[ws.id] or nil
    hl.workspace_rule({ workspace = tostring(ws.id), layout = monocle[ws.id] and "monocle" or "dwindle" })
end, "Toggle monocle layout")

-- super + r: rotate (closest to `bspc node @/ -R 90`)
bind(mod .. " + R", hl.dsp.layout("togglesplit"), "Toggle split direction")

-- focus / swap with hjkl
local dirs = { H = "left", J = "down", K = "up", L = "right" }
local presel = { H = "l", J = "d", K = "u", L = "r" }
for key, dir in pairs(dirs) do
    bind(mod .. " + " .. key,         hl.dsp.focus({ direction = dir }),       "Focus " .. dir)
    bind(mod .. " + SHIFT + " .. key, hl.dsp.window.swap({ direction = dir }), "Swap " .. dir)
    bind(mod .. " + CTRL + " .. key,  hl.dsp.layout("preselect " .. presel[key]), "Preselect " .. dir)
end

-- super + alt + hjkl: resize (bspwm moved the edge by 10 px; 40 px feels similar at 4K)
local step = 40
bind(mod .. " + ALT + H", hl.dsp.window.resize({ x = -step, y = 0, relative = true }), "Narrower", { repeating = true })
bind(mod .. " + ALT + L", hl.dsp.window.resize({ x = step,  y = 0, relative = true }), "Wider",    { repeating = true })
bind(mod .. " + ALT + K", hl.dsp.window.resize({ x = 0, y = -step, relative = true }), "Shorter",  { repeating = true })
bind(mod .. " + ALT + J", hl.dsp.window.resize({ x = 0, y = step,  relative = true }), "Taller",   { repeating = true })

-- super + c / grave / tab: next window, last window, last workspace
bind(mod .. " + C",     hl.dsp.window.cycle_next(), "Focus next window")
bind(mod .. " + grave", hl.dsp.focus({ last = true }), "Focus last window")
bind(mod .. " + TAB",   hl.dsp.focus({ workspace = "previous" }), "Focus last workspace")

-- workspaces
for i = 1, 10 do
    local key = i % 10
    bind(mod .. " + " .. key,         hl.dsp.focus({ workspace = i }),       "Go to workspace " .. i)
    bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }), "Move window to workspace " .. i)
end
bind(mod .. " + bracketleft",  hl.dsp.focus({ workspace = "m-1" }), "Previous workspace")
bind(mod .. " + bracketright", hl.dsp.focus({ workspace = "m+1" }), "Next workspace")
bind(mod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }), "Next workspace")
bind(mod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }), "Previous workspace")

-- super + v hides a window, super + shift + v shows the hidden ones (bspwm's hidden flag)
bind(mod .. " + V",         hl.dsp.window.move({ workspace = "special:hidden", follow = false }), "Hide window")
bind(mod .. " + SHIFT + V", hl.dsp.workspace.toggle_special("hidden"), "Show hidden windows")

-- mouse
bind(mod .. " + mouse:272", hl.dsp.window.drag(),   "Drag window",   { mouse = true })
bind(mod .. " + mouse:273", hl.dsp.window.resize(), "Resize window", { mouse = true })

-- programs
bind(mod .. " + RETURN", run("alacritty"), "Terminal")
bind(mod .. " + SPACE",  run("rofi -show combi"), "Launcher")
bind(mod .. " + D",      run("dunstctl context"), "Notification actions")
bind(mod .. " + I",      hl.dsp.workspace.toggle_special("dashboard"), "Show/hide conky dashboard")
bind(mod .. " + U",      run(bin .. "switch_sound_profiles"), "Switch sound profile")
bind(mod .. " + N",      run("feh " .. home .. "/mollie-retry-schema.png"), "Mollie retry schema")
bind("XF86HomePage",     run("chromium google.com"), "Browser")
bind("XF86Calculator",   run("gnome-calculator"), "Calculator")

-- screenshots: maim/xclip/flameshot become grim/slurp/wl-copy/satty
bind("Print",               run(bin .. "screenshot full"),     "Screenshot (saved + clipboard)")
bind(mod .. " + Print",     run(bin .. "screenshot region"),   "Screenshot of a region (saved + clipboard)")
bind("SHIFT + ALT + M",     run(bin .. "screenshot clip"),     "Region to clipboard")
bind("SHIFT + ALT + P",     run(bin .. "screenshot annotate"), "Region, annotate (flameshot gui)")

-- media keys; volumectl also shows the volume notification
bind("XF86AudioRaiseVolume", run(bin .. "volumectl up 2"),     "Volume up",   { locked = true, repeating = true })
bind("XF86AudioLowerVolume", run(bin .. "volumectl down 2"),   "Volume down", { locked = true, repeating = true })
bind("XF86AudioMute",        run(bin .. "volumectl toggle-mute"), "Mute",     { locked = true })
bind("XF86AudioNext", run("playerctl next"),       "Next track", { locked = true })
bind("XF86AudioPlay", run("playerctl play-pause"), "Play/pause", { locked = true })
bind("XF86AudioPrev", run("playerctl previous"),   "Previous track", { locked = true })
-- mouse thumb wheel (button6/7 in sxhkdrc)
bind("mouse_left",  run(bin .. "volumectl up 2"),   "Volume up (thumb wheel)")
bind("mouse_right", run(bin .. "volumectl down 2"), "Volume down (thumb wheel)")

-------------------
---- AUTOSTART ----
-------------------
-- Run once per session (not on config reload), after the host file had its say.
-- Processes started by a previous bspwm session survive logout, so replace them.

AUTOSTART = {
    "waybar",
    "dunst",
    "hypridle",
    "systemctl --user start hyprpolkitagent",
    "nm-applet --indicator",
    "blueman-applet",
    "awww-daemon",
    "sh -c 'pkill -x wallpaper.sh; exec " .. bin .. "wallpaper.sh'",
}

hl.on("hyprland.start", function()
    for _, cmd in ipairs(AUTOSTART) do hl.exec_cmd(cmd) end
end)

-------------------
---- HOST ---------
-------------------

local host_file = home .. "/.config/hypr/hosts/" .. host .. ".lua"
local f = io.open(host_file)
if f then
    f:close()
    dofile(host_file)
end
