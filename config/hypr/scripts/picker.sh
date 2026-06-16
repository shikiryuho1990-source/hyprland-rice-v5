#!/bin/bash
# Color picker using hyprpicker

color=$(hyprpicker -a -n)
if [ -n "$color" ]; then
    notify-send -i "preferences-color" "Color Picked" "$color"
fi
