# emilia: machine-specific startup, sourced by bspwmrc (zsh).
# Runs again on every `bspc wm -r`, so each program is restarted or started once.

run_once() { pgrep -x "$1" >/dev/null || "$@" & }

bspc monitor HDMI-0 -d 1 2 3 4 5 6 7 8 9 10

# keyboard: caps lock as escape (layout itself is set in ~/.xprofile)
setxkbmap -option caps:escape

pkill -x wallpaper.sh
wallpaper.sh &

# tray and applets
pkill -x stalonetray
stalonetray -i 24 -geometry 1x1-1+0 -bg '#232136' &
run_once nm-applet
run_once blueman-applet
run_once lxpolkit                 # polkit password prompts
run_once 1password --silent

pkill redshift
redshift-gtk -m randr -r -l 52.0685:4.5094 -t 5700:1500 &

pkill -x picom
picom --config ~/.config/picom.conf -b

# screen lock after 5 min; top-right corner disables it
pkill -x xautolock
xautolock -corners "0-00" -time 5 -locker lock.sh &!

pgrep -f cc_token_monitor >/dev/null || cc_token_monitor &

# notify when earlyoom kills something
pgrep -f 'journalctl.*earlyoom' >/dev/null ||
    (sleep 5 && journalctl -S "$(date "+%F %T")" --no-pager -f -u earlyoom.service |
        grep --line-buffered "sending" | notifier "EarlyOOM" &)
