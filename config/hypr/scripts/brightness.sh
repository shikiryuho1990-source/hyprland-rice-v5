#!/bin/bash
# Brightness control

iDIR="$HOME/.config/hypr/scripts/icons"
mkdir -p "$iDIR"

get_brightness() {
    brightnessctl -m | awk -F, '{print $4}' | tr -d '%'
}

notify_user() {
    local br=$(get_brightness)
    notify-send -h string:x-canonical-private-synchronous:sys-notify -u low -i "$iDIR/brightness.png" "Brightness: ${br}%"
}

inc() {
    brightnessctl set +5% && notify_user
}

dec() {
    brightnessctl set 5%- && notify_user
}

case "${1:-}" in
    --inc) inc ;;
    --dec) dec ;;
    --get) get_brightness ;;
    *) get_brightness ;;
esac
