#!/bin/bash
# Wallpaper manager using swww

WALLPAPER_DIR="$HOME/wallpapers"
CACHE_FILE="$HOME/.cache/current-wallpaper"
INDEX_FILE="$HOME/.cache/wallpaper-index"

[ -d "$WALLPAPER_DIR" ] || mkdir -p "$WALLPAPER_DIR"

get_wallpapers() {
    find "$WALLPAPER_DIR" -maxdepth 1 -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \) | sort
}

init() {
    local wp=$(get_wallpapers | head -n1)
    if [ -n "$wp" ]; then
        swww img "$wp" --transition-type grow --transition-pos 0.5,0.5
        echo "$wp" > "$CACHE_FILE"
    fi
}

random() {
    local wallpapers=($(get_wallpapers))
    local count=${#wallpapers[@]}
    [ $count -eq 0 ] && exit 1
    local idx=$((RANDOM % count))
    local wp="${wallpapers[$idx]}"
    swww img "$wp" --transition-type grow --transition-pos 0.5,0.5 --transition-duration 1.5
    echo "$wp" > "$CACHE_FILE"
    notify-send -i "preferences-desktop-wallpaper" "Wallpaper Changed" "$(basename "$wp")"
}

select_wp() {
    local wp=$(get_wallpapers | while read -r f; do
        echo -en "$(basename "$f")\0icon\x1f$f\n"
    done | wofi --dmenu --prompt "Wallpaper" --style ~/.config/wofi/style.css)
    [ -n "$wp" ] || exit 0
    local fullpath="$WALLPAPER_DIR/$wp"
    [ -f "$fullpath" ] || exit 1
    swww img "$fullpath" --transition-type grow --transition-pos 0.5,0.5 --transition-duration 1.5
    echo "$fullpath" > "$CACHE_FILE"
}

next() {
    local wallpapers=($(get_wallpapers))
    local count=${#wallpapers[@]}
    [ $count -eq 0 ] && exit 1
    local idx=$(cat "$INDEX_FILE" 2>/dev/null || echo 0)
    idx=$(( (idx + 1) % count ))
    echo "$idx" > "$INDEX_FILE"
    swww img "${wallpapers[$idx]}" --transition-type grow --transition-pos 0.5,0.5
}

prev() {
    local wallpapers=($(get_wallpapers))
    local count=${#wallpapers[@]}
    [ $count -eq 0 ] && exit 1
    local idx=$(cat "$INDEX_FILE" 2>/dev/null || echo 0)
    idx=$(( (idx - 1 + count) % count ))
    echo "$idx" > "$INDEX_FILE"
    swww img "${wallpapers[$idx]}" --transition-type grow --transition-pos 0.5,0.5
}

case "${1:-}" in
    --init|-i) init ;;
    --random|-r) random ;;
    --select|-s) select_wp ;;
    --next|-n) next ;;
    --prev|-p) prev ;;
    *) random ;;
esac
