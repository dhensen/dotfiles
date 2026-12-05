#!/bin/sh
# put machine dependent stuff here

pkill -x wallpaper.sh
wallpaper.sh &

nm-applet &
picom -b
# polybar has its own tray; stalonetray only for the lemonbar fallback
command -v polybar >/dev/null || stalonetray &

#redshift -m randr -r -l 52.0685:4.5094 -t 5700:2700 &
redshift-gtk -m randr -r -l 52.0685:4.5094 -t 5700:2700 &
init_lock &

