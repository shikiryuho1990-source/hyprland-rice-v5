#!/bin/bash
# Volume control with notifications

iDIR="$HOME/.config/hypr/scripts/icons"
mkdir -p "$iDIR"

get_volume() {
    pamixer --get-volume
}

get_icon() {
    local vol=$(get_volume)
    if [ "$(pamixer --get-mute)" = "true" ]; then
        echo "$iDIR/volume-mute.png"
    elif [ "$vol" -le 30 ]; then
        echo "$iDIR/volume-low.png"
    elif [ "$vol" -le 60 ]; then
        echo "$iDIR/volume-mid.png"
    else
        echo "$iDIR/volume-high.png"
    fi
}

notify_user() {
    local vol=$(get_volume)
    local icon=$(get_icon)
    notify-send -h string:x-canonical-private-synchronous:sys-notify -u low -i "$icon" "Volume: ${vol}%"
}

inc_volume() {
    pamixer -i 5 && notify_user
}

dec_volume() {
    pamixer -d 5 && notify_user
}

toggle_mute() {
    if [ "$(pamixer --get-mute)" = "false" ]; then
        pamixer -m
        notify-send -h string:x-canonical-private-synchronous:sys-notify -u low -i "$iDIR/volume-mute.png" "Volume Muted"
    else
        pamixer -u
        notify_user
    fi
}

toggle_mic() {
    if [ "$(pamixer --default-source --get-mute)" = "false" ]; then
        pamixer --default-source -m
        notify-send -h string:x-canonical-private-synchronous:sys-notify -u low -i "$iDIR/microphone-mute.png" "Mic Muted"
    else
        pamixer --default-source -u
        notify-send -h string:x-canonical-private-synchronous:sys-notify -u low -i "$iDIR/microphone.png" "Mic Unmuted"
    fi
}

case "${1:-}" in
    --inc) inc_volume ;;
    --dec) dec_volume ;;
    --toggle) toggle_mute ;;
    --toggle-mic) toggle_mic ;;
    --get) get_volume ;;
    *) get_volume ;;
esac
