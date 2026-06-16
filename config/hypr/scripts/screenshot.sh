#!/bin/bash
# Screenshot utility using grimblast

SCREENSHOT_DIR="$HOME/Pictures/Screenshots"
mkdir -p "$SCREENSHOT_DIR"

filename() {
    echo "$SCREENSHOT_DIR/screenshot_$(date +%Y%m%d_%H%M%S).png"
}

notify() {
    local file="$1"
    notify-send -i "$file" "Screenshot Saved" "$(basename "$file")"
}

full() {
    local file=$(filename)
    grimblast --notify save screen "$file"
}

area() {
    local file=$(filename)
    grimblast --notify save area "$file"
}

window() {
    local file=$(filename)
    grimblast --notify save active "$file"
}

clipboard() {
    grimblast --notify copy screen
}

case "${1:-}" in
    --full|-f) full ;;
    --area|-a) area ;;
    --window|-w) window ;;
    --clipboard|-c) clipboard ;;
    *) area ;;
esac
