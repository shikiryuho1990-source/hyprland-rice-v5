#!/bin/bash
# Bluetooth menu using wofi + bluetoothctl

bt_list() {
    bluetoothctl devices | while read -r _ mac name; do
        info=$(bluetoothctl info "$mac" 2>/dev/null)
        if echo "$info" | grep -q "Connected: yes"; then
            echo "[Connected] $name"
        else
            echo "            $name"
        fi
    done
}

selected=$(bt_list | wofi --dmenu --prompt "Bluetooth" --style ~/.config/wofi/style.css)
[ -z "$selected" ] && exit 0

name=$(echo "$selected" | sed 's/^\[.*\] //')
mac=$(bluetoothctl devices | grep "$name" | awk '{print $2}')
[ -z "$mac" ] && exit 1

if echo "$selected" | grep -q "Connected"; then
    bluetoothctl disconnect "$mac"
    notify-send "Bluetooth" "Disconnected from $name"
else
    bluetoothctl connect "$mac"
    notify-send "Bluetooth" "Connected to $name"
fi
