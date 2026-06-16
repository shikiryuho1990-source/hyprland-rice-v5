#!/bin/bash
# Theme Switcher for Hyprland
# Usage: theme-switcher.sh [--theme <name>] [--random] [--list]

THEME_DIR="$HOME/.config/hypr/themes"
CURRENT_LINK="$THEME_DIR/current"
WALLPAPER_DIR="$HOME/wallpapers"

THEMES=(dark catppuccin nord gruvbox dracula tokyo-night everforest rose-pine)

show_notification() {
    local title="$1"
    local body="$2"
    local icon="$3"
    if command -v notify-send &>/dev/null; then
        notify-send -i "$icon" "$title" "$body"
    fi
}

apply_theme() {
    local theme="$1"
    local theme_path="$THEME_DIR/$theme"

    if [ ! -d "$theme_path" ]; then
        echo "Theme '$theme' not found!"
        exit 1
    fi

    # Update symlink
    rm -f "$CURRENT_LINK"
    cp -r "$theme_path" "$CURRENT_LINK"

    # Symlink colors for all apps
    for app in waybar wofi swaync wlogout; do
        if [ -f "$HOME/.config/$app/$theme.css" ]; then
            rm -f "$HOME/.config/$app/current.css"
            cp "$HOME/.config/$app/$theme.css" "$HOME/.config/$app/current.css"
        fi
    done

    # Symlink kitty theme
    if [ -f "$HOME/.config/kitty/$theme.conf" ]; then
        rm -f "$HOME/.config/kitty/current-theme.conf"
        cp "$HOME/.config/kitty/$theme.conf" "$HOME/.config/kitty/current-theme.conf"
    fi

    # Reload hyprland
    hyprctl reload &>/dev/null

    # Reload waybar
    killall waybar 2>/dev/null || true
    waybar &>/dev/null &

    # Reload swaync
    killall swaync 2>/dev/null || true
    swaync &>/dev/null &

    # Apply GTK theme
    if [ -f "$theme_path/gtk-theme.sh" ]; then
        bash "$theme_path/gtk-theme.sh"
    fi

    # Apply wallpaper
    if [ -f "$theme_path/wallpaper" ]; then
        local wp=$(cat "$theme_path/wallpaper")
        if [ -f "$WALLPAPER_DIR/$wp" ]; then
            swww img "$WALLPAPER_DIR/$wp" --transition-type grow --transition-pos 0.5,0.5 --transition-duration 1.5
        fi
    fi

    show_notification "Theme Applied" "Theme: $theme" "preferences-color"
    echo "Theme '$theme' applied successfully!"
}

list_themes() {
    echo "Available themes:"
    for t in "${THEMES[@]}"; do
        if [ -d "$THEME_DIR/$t" ]; then
            if [ "$(readlink -f "$CURRENT_LINK")" = "$(readlink -f "$THEME_DIR/$t")" ]; then
                echo "  → $t (active)"
            else
                echo "    $t"
            fi
        fi
    done
}

random_theme() {
    local count=${#THEMES[@]}
    local idx=$((RANDOM % count))
    apply_theme "${THEMES[$idx]}"
}

# Interactive selector with wofi
interactive_select() {
    local selected=$(printf '%s\n' "${THEMES[@]}" | wofi --dmenu --prompt "Select Theme" --style ~/.config/wofi/style.css)
    [ -n "$selected" ] && apply_theme "$selected"
}

# Main
case "${1:-}" in
    --theme|-t)
        apply_theme "$2"
        ;;
    --random|-r)
        random_theme
        ;;
    --list|-l)
        list_themes
        ;;
    *)
        interactive_select
        ;;
esac
