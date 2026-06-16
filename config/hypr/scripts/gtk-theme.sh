#!/bin/bash
# Apply current theme to GTK apps
# This is called by theme-switcher

THEME_DIR="$HOME/.config/hypr/themes/current"

if [ -f "$THEME_DIR/gtk-theme.sh" ]; then
    bash "$THEME_DIR/gtk-theme.sh"
else
    # Default dark
    gsettings set org.gnome.desktop.interface gtk-theme "Adwaita-dark"
    gsettings set org.gnome.desktop.interface color-scheme "prefer-dark"
    gsettings set org.gnome.desktop.interface icon-theme "Papirus-Dark"
    gsettings set org.gnome.desktop.interface cursor-theme "capitaine-cursors"
fi
