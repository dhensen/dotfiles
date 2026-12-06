-- emilia: GTX 1060 (nvidia-580xx), one 3840x1600 monitor at 75 Hz on HDMI.
-- Loaded at the end of hyprland.lua. Counterpart of emilia.bspwm.sh + .xprofile.

-- monitor (xrandr's HDMI-0 is HDMI-A-1 under Wayland)
hl.monitor({ output = "HDMI-A-1", mode = "3840x1600@75", position = "0x0", scale = 1 })
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 }) -- anything else plugged in

-- NVIDIA proprietary driver
hl.env("LIBVA_DRIVER_NAME", "nvidia")
hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
hl.env("NVD_BACKEND", "direct")
hl.config({
    cursor = { no_hardware_cursors = true }, -- hardware cursors are unreliable on NVIDIA
})

hl.env("SA_PYTHON_PATH", os.getenv("HOME") .. "/.virtualenvs/standard-arbitrage-L4UDjNN2/bin/python")

-- keyboard: us / us-alt-intl (dead keys), both shifts toggle; caps lock is escape
hl.config({
    input = {
        kb_layout  = "us,us",
        kb_variant = ",alt-intl",
        kb_options = "grp:shifts_toggle,caps:escape",
    },
})

hl.on("hyprland.start", function()
    hl.exec_cmd("1password --silent")
    -- night light, as redshift-gtk did (with a tray icon); redshift from bspwm may still run
    hl.exec_cmd("pkill -x redshift-gtk; pkill -x redshift")
    hl.exec_cmd("gammastep-indicator -l 52.0685:4.5094 -t 5700:1500")
    hl.exec_cmd("conky -c " .. os.getenv("HOME") .. "/.config/conky/.conkyrc.emilia-wayland")
    -- notify when earlyoom kills something
    -- notify when earlyoom kills something (once: bspwm may have left one running)
    hl.exec_cmd([[sh -c 'pgrep -f "^journalctl .*earlyoom" >/dev/null && exit; sleep 5; journalctl -S "$(date "+%F %T")" --no-pager -f -u earlyoom.service | grep --line-buffered sending | notifier EarlyOOM']])
end)
