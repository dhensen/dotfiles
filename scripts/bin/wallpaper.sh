#!/bin/bash
# Rotate a random wallpaper every $WALLPAPER_INTERVAL (default 2m).
# Uses the first folder that exists: $WALLPAPER_DIR, ~/Pictures/Wallpapers,
# ~/dotfiles/wallpapers/Pictures/Wallpapers. Subfolders (e.g. old/) are skipped.

interval=${WALLPAPER_INTERVAL:-2m}

dir=
for d in "$WALLPAPER_DIR" ~/Pictures/Wallpapers ~/dotfiles/wallpapers/Pictures/Wallpapers; do
    [ -n "$d" ] && [ -d "$d" ] && { dir=$d; break; }
done

if [ -z "$dir" ]; then
    notify-send -u critical "wallpaper.sh" "No wallpaper folder found" 2>/dev/null
    echo "wallpaper.sh: no wallpaper folder found" >&2
    exit 1
fi

last=
while true; do
    mapfile -d '' images < <(find -L "$dir" -maxdepth 1 -type f \
        \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \) -print0)

    if [ ${#images[@]} -eq 0 ]; then
        echo "wallpaper.sh: no images in $dir" >&2
    else
        # pick a random image, avoiding the one currently shown
        pick=${images[RANDOM % ${#images[@]}]}
        if [ ${#images[@]} -gt 1 ]; then
            while [ "$pick" = "$last" ]; do
                pick=${images[RANDOM % ${#images[@]}]}
            done
        fi
        # --no-fehbg: don't rewrite ~/.fehbg every rotation
        feh --no-fehbg --bg-fill "$pick" && last=$pick
    fi

    sleep "$interval"
done
