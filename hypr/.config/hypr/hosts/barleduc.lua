-- barleduc: ThinkPad with a Dell U3223QE (4K) and a second screen when docked.
-- Loaded at the end of the shared hyprland.lua. barleduc keeps its own setup
-- (keys, look, waybar, lock screen): the shared binds, window rules and
-- autostart are replaced here, and shared settings it never had are reset.

local home = os.getenv("HOME")

for _, b in ipairs(SHARED_BINDS) do b:remove() end
for _, r in ipairs(SHARED_RULES) do r:set_enabled(false) end

-- greetd starts Hyprland through ~/bin/start_hyprland, which used 24 px cursors
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

------------------
---- MONITORS ----
------------------

-- hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

hl.monitor({ output = "eDP-1", mode = "preferred", position = "0x0",    scale = 1 })
hl.monitor({ output = "DP-4",  mode = "preferred", position = "1920x0", scale = 1.5 }) -- 4K 32", logical 2560x1440
hl.monitor({ output = "DP-6",  mode = "preferred", position = "4480x0", scale = 1 }) -- right of the scaled DP-4 (1920 + 2560)


--------------------
---- WORKSPACES ----
--------------------

-- 10 workspaces per enabled monitor, like bspwm desktops, numbered in monitor_order:
-- with all three on, 1-10 on eDP-1, 11-20 on DP-4, 21-30 on DP-6; with only the Dell
-- on (laptop screen disabled by kanshi), just 1-10 on DP-4.
-- Persistent, so they always exist (and waybar shows them) even when empty.
local workspaces_per_monitor = 10
local monitor_order = { "eDP-1", "DP-4", "DP-6" }

-- Enabled monitors, known ones first in monitor_order, unknown ones after by id.
local function active_monitors()
    local rank = {}
    for i, name in ipairs(monitor_order) do rank[name] = i end
    local list = {}
    for _, m in ipairs(hl.get_monitors()) do list[#list + 1] = m end
    table.sort(list, function(a, b)
        local ra, rb = rank[a.name] or (100 + a.id), rank[b.name] or (100 + b.id)
        return ra < rb
    end)
    return list
end

-- monitor name -> first workspace id minus one, for the monitors enabled right now
local function monitor_offsets()
    local offsets = {}
    for mi, m in ipairs(active_monitors()) do
        offsets[m.name] = (mi - 1) * workspaces_per_monitor
    end
    return offsets
end

local function monitor_signature()
    local names = {}
    for _, m in ipairs(active_monitors()) do names[#names + 1] = m.name end
    return table.concat(names, ",")
end

-- Monitors aren't known yet during the very first load; fall back to all of them.
local loaded_signature = monitor_signature()
local offsets_at_load = monitor_offsets()
if loaded_signature == "" then
    for mi, name in ipairs(monitor_order) do offsets_at_load[name] = (mi - 1) * workspaces_per_monitor end
end

for name, offset in pairs(offsets_at_load) do
    for i = 1, workspaces_per_monitor do
        hl.workspace_rule({
            workspace  = tostring(offset + i),
            monitor    = name,
            persistent = true,
        })
    end
end

-- Workspace `i` (1-10) of the focused monitor, e.g. 3 on the first monitor but 13 on the second.
local function local_workspace(i)
    local offsets = monitor_offsets()
    for _, m in ipairs(hl.get_monitors()) do
        if m.focused then
            return (offsets[m.name] or 0) + i
        end
    end
    return i
end

-- Windows on a workspace outside its monitor's range (e.g. 13 after the monitor that
-- owned 11-20 went away) move to the same slot in range (3 on a monitor owning 1-10).
local function rehome_windows()
    local offsets = monitor_offsets()
    for _, ws in ipairs(hl.get_workspaces()) do
        local offset = ws.monitor and offsets[ws.monitor.name]
        if ws.id and ws.id > 0 and offset and not ws.is_empty
            and (ws.id <= offset or ws.id > offset + workspaces_per_monitor) then
            local target = offset + (ws.id - 1) % workspaces_per_monitor + 1
            for _, w in ipairs(ws:get_windows()) do
                hl.dispatch(hl.dsp.window.move({ workspace = target, window = "address:" .. w.address, follow = false }))
            end
        end
    end
end

-- When monitors are enabled/disabled, reload so the persistent rules match, then rehome.
local function on_monitors_changed()
    if monitor_signature() ~= loaded_signature then
        hl.dispatch(hl.dsp.reload_config())
    end
end
hl.on("monitor.added", on_monitors_changed)
hl.on("monitor.removed", on_monitors_changed)
hl.on("monitor.layout_changed", on_monitors_changed)
hl.on("config.reloaded", rehome_windows)


-------------------
---- AUTOSTART ----
-------------------

AUTOSTART = {
    "waybar -c " .. home .. "/.config/waybar/barleduc/config.jsonc -s " .. home .. "/.config/waybar/barleduc/style.css",
    "hypridle -c " .. home .. "/.config/hypr/hosts/barleduc/hypridle.conf",
    "systemctl --user start gammastep.service", -- night light, config in ~/.config/gammastep/config.ini
    "kanshi", -- output profiles on hotplug, see ~/.config/kanshi/config
    home .. "/bin/hypr_bluetooth_watch",
    "swaybg --image " .. home .. "/Pictures/Wallpapers/wallhaven-wyljqx.jpg --output '*' --mode fill",
}

------------------
---- SETTINGS ----
------------------

hl.config({
    input = {
        kb_file    = "",
        kb_layout  = "",
        kb_variant = "",
        kb_model   = "",
        kb_options = "caps:escape",
        kb_rules   = "",

        repeat_delay = 180,
        repeat_rate  = 35,

        follow_mouse = 1,

        touchpad = {
            natural_scroll       = true,
            disable_while_typing = false,
        },

        sensitivity = -0.1, -- -1.0 - 1.0, 0 means no modification.
    },

    general = {
        gaps_in     = 5,
        gaps_out    = { top = 3, right = 10, bottom = 10, left = 10 }, -- small top gap under waybar
        border_size = 3,

        col = {
            active_border   = "rgba(ffffff33)",
            inactive_border = "rgba(33333366)",
        },
    },

    decoration = {
        rounding = 5,

        blur = {
            enabled           = false, -- nothing translucent uses it; saves GPU work at 4K
            size              = 3, -- minimum 1
            passes            = 1, -- minimum 1
            new_optimizations = true,
        },
    },

    animations = {
        enabled = true,
    },
})

-- Short animations with fast-settling curves: fewer frames per animation means a dropped
-- frame at 4K is less noticeable. Workspaces fade rather than slide a full 4K screen.
-- speed is in tenths of a second.
hl.curve("easeOutQuint", { type = "bezier", points = { {0.23, 1}, {0.32, 1} } })
hl.curve("almostLinear", { type = "bezier", points = { {0.5, 0.5}, {0.75, 1} } })
hl.curve("quick",        { type = "bezier", points = { {0.15, 0}, {0.1, 1} } })

hl.animation({ leaf = "windows",    enabled = true, speed = 3,   bezier = "easeOutQuint" })
hl.animation({ leaf = "windowsIn",  enabled = true, speed = 3,   bezier = "easeOutQuint", style = "popin 87%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 1.5, bezier = "quick",        style = "popin 87%" })
hl.animation({ leaf = "border",     enabled = true, speed = 3,   bezier = "easeOutQuint" })
hl.animation({ leaf = "fade",       enabled = true, speed = 2,   bezier = "quick" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 2,   bezier = "almostLinear", style = "fade" })


-- shared settings barleduc never set: back to Hyprland's defaults
hl.config({
    decoration = { shadow = { enabled = true } },
    dwindle    = { preserve_split = false, force_split = 0 },
    input      = { kb_layout = "", numlock_by_default = false },
})
hl.animation({ leaf = "layers",  enabled = true, speed = 3.81, bezier = "easeOutQuint" }) -- Hyprland default
hl.animation({ leaf = "fadeIn",  enabled = true, speed = 2, bezier = "quick" })
hl.animation({ leaf = "fadeOut", enabled = true, speed = 2, bezier = "quick" })

---------------------
---- KEYBINDINGS ----
---------------------

local mainMod = "SUPER"

-- mouse binds
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true, description = "Drag window" })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true, description = "Resize window" })

hl.bind(mainMod .. " + Q",      hl.dsp.exec_cmd("kitty"),     { description = "Open kitty" })
hl.bind(mainMod .. " + RETURN", hl.dsp.exec_cmd("alacritty"), { description = "Open alacritty" })
hl.bind(mainMod .. " + W",      hl.dsp.window.close(),        { description = "Close window" })
hl.bind(mainMod .. " + ALT + Q", hl.dsp.exit(), { description = "Exit Hyprland" })
hl.bind(mainMod .. " + E",      hl.dsp.exec_cmd("thunar"),    { description = "Open file manager" })
hl.bind(mainMod .. " + V",      hl.dsp.window.float({ action = "toggle" }), { description = "Toggle floating" })
hl.bind(mainMod .. " + SPACE",  hl.dsp.exec_cmd("wofi --show drun"), { description = "App launcher" })
hl.bind(mainMod .. " + slash",  hl.dsp.exec_cmd(home .. "/bin/hypr_cheatsheet"), { description = "Toggle keybind cheatsheet" })
hl.bind(mainMod .. " + SHIFT + H", hl.dsp.exec_cmd(home .. "/bin/hypr_hide_private"), { description = "Hide Tor and Firefox private windows, unhide with password" })
hl.bind(mainMod .. " + SHIFT + L", hl.dsp.exec_cmd(home .. "/bin/hypr_list_hidden"), { description = "List hidden private windows (password)" })
hl.bind(mainMod .. " + Escape", hl.dsp.exec_cmd("loginctl lock-session"), { description = "Lock screen (hides private windows)" })
hl.bind(mainMod .. " + P",      hl.dsp.window.pseudo(),       { description = "Toggle pseudotile" })
hl.bind(mainMod .. " + F",         hl.dsp.window.fullscreen({ mode = "fullscreen" }), { description = "Toggle fullscreen (covers bar)" })
hl.bind(mainMod .. " + SHIFT + F", hl.dsp.window.fullscreen({ mode = "maximized" }),  { description = "Toggle maximize (keeps bar and gaps)" })

-- Monocle like bspwm's `bspc desktop -l next`: toggle the focused workspace between
-- Hyprland's monocle layout (every window full size, stacked) and normal tiling.
-- A workspace rule set at runtime overrides the one from config; a config reload
-- (editing this file, or a monitor change) puts every workspace back to tiling.
local monocle_workspaces = {}
hl.bind(mainMod .. " + M", function()
    for _, m in ipairs(hl.get_monitors()) do
        if m.focused and m.active_workspace and m.active_workspace.id then
            local id = m.active_workspace.id
            monocle_workspaces[id] = not monocle_workspaces[id] or nil
            hl.workspace_rule({
                workspace = tostring(id),
                layout    = monocle_workspaces[id] and "monocle" or "dwindle",
            })
        end
    end
end, { description = "Toggle monocle layout on this workspace" })

hl.bind(mainMod .. " + h", hl.dsp.focus({ direction = "left" }),  { description = "Focus left" })
hl.bind(mainMod .. " + l", hl.dsp.focus({ direction = "right" }), { description = "Focus right" })
hl.bind(mainMod .. " + k", hl.dsp.focus({ direction = "up" }),    { description = "Focus up" })
hl.bind(mainMod .. " + j", hl.dsp.focus({ direction = "down" }),  { description = "Focus down" })

-- mainMod + [0-9] switches to workspace 1-10 *of the focused monitor* (11-20 on the
-- second monitor, etc.), mainMod + SHIFT + [0-9] moves the window there.
for i = 1, 10 do
    local key = i % 10 -- 10 maps to key 0
    hl.bind(mainMod .. " + " .. key, function()
        hl.dispatch(hl.dsp.focus({ workspace = local_workspace(i) }))
    end, { description = "Go to workspace " .. i .. " of this monitor" })
    hl.bind(mainMod .. " + SHIFT + " .. key, function()
        hl.dispatch(hl.dsp.window.move({ workspace = local_workspace(i) }))
    end, { description = "Move window to workspace " .. i .. " of this monitor" })
end

-- m-1 / m+1 cycle through the workspaces of the focused monitor (wraps around)
hl.bind(mainMod .. " + bracketleft",  hl.dsp.focus({ workspace = "m-1" }), { description = "Previous workspace on this monitor" })
hl.bind(mainMod .. " + bracketright", hl.dsp.focus({ workspace = "m+1" }), { description = "Next workspace on this monitor" })
hl.bind(mainMod .. " + SHIFT + bracketleft",  hl.dsp.window.move({ workspace = "m-1" }), { description = "Move window to previous workspace on this monitor" })
hl.bind(mainMod .. " + SHIFT + bracketright", hl.dsp.window.move({ workspace = "m+1" }), { description = "Move window to next workspace on this monitor" })

hl.bind(mainMod .. " + TAB",         hl.dsp.focus({ workspace = "previous" }),       { description = "Switch to previous workspace" })
hl.bind(mainMod .. " + SHIFT + TAB", hl.dsp.window.move({ workspace = "previous" }), { description = "Move window to previous workspace" })

hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }), { description = "Next workspace" })
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }), { description = "Previous workspace" })

-- laptop backlight (works on the lock screen too, repeats while held)
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"), { locked = true, repeating = true, description = "Brightness up" })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"), { locked = true, repeating = true, description = "Brightness down" })

-- volume (works on the lock screen too, capped at 100%)
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true, description = "Volume up" })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      { locked = true, repeating = true, description = "Volume down" })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     { locked = true, description = "Toggle mute" })
hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),   { locked = true, description = "Toggle microphone mute" })

-- other laptop keys
-- (the Bluetooth key is toggled by the kernel, hypr_bluetooth_watch shows the new state)
hl.bind("XF86Display", hl.dsp.exec_cmd("nwg-displays"), { description = "Display settings" })
