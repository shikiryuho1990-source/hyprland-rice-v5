# Hyprland Minimal Modern Rice

> Inspired by Archcraft Premium. Minimalis, modern, full feature, dengan theme switcher.

## Compatibility

- **v0.53-0.54**: Config `.conf` dengan syntax terbaru (gestures, window rules, decoration blocks)
- **v0.55+**: Config sekarang pakai Lua (`.lua`). Config ini belum support v0.55+ secara native.
  Untuk v0.55+, perlu konversi manual atau tunggu update.

## Fitur

- **8 Tema Built-in**: dark, catppuccin, nord, gruvbox, dracula, tokyo-night, everforest, rose-pine
- **Theme Switcher**: GUI dengan wofi atau random switch via keybind
- **Auto Install**: `./install.sh` otomatis cek dependency, backup config lama, symlink config baru
- **Full Feature**: waybar, wofi, swaync, wlogout, hyprlock, hypridle, swww, screenshot, volume/brightness OSD, clipboard, emoji picker, color picker, WiFi/Bluetooth menu
- **Modern Animations**: smooth animations, blur, rounded corners, shadows
- **Workspace Rules**: auto-assign apps ke workspace (browser→1, terminal→2, file→3, code→4, chat→5, music→6, game→9, vm→10)

## Install

```bash
cd hyprland-rice
./install.sh
```

Script akan:
1. Cek dan install dependency yang belum ada (skip kalau sudah ada)
2. Backup config lama ke `~/.config/backup-hyprland-YYYYMMDD-HHMMSS`
3. Symlink config baru
4. Set tema default

## Keybinds

| Keybind | Action |
|---------|--------|
| `SUPER + Enter` | Terminal (kitty) |
| `SUPER + Q` | Tutup window |
| `SUPER + M` | Exit Hyprland |
| `SUPER + D` | App launcher (wofi) |
| `SUPER + Shift + D` | Run menu |
| `SUPER + E` | File manager |
| `SUPER + F` | Fullscreen |
| `SUPER + Space` | Toggle floating |
| `SUPER + 1-0` | Workspace 1-10 |
| `SUPER + Shift + 1-0` | Move to workspace |
| `SUPER + S` | Special workspace (scratchpad) |
| `SUPER + Tab` | Switch window |
| `SUPER + P` | Color picker |
| `SUPER + Shift + R` | Theme switcher (wofi) |
| `SUPER + Shift + T` | Random theme |
| `SUPER + L` | Lock screen |
| `SUPER + Shift + E` | Logout menu |
| `Print` | Screenshot full |
| `SUPER + Print` | Screenshot area |
| `SUPER + Shift + Print` | Screenshot window |
| `SUPER + W` | Random wallpaper |
| `SUPER + Shift + W` | Select wallpaper |
| `SUPER + [ / ]` | Prev/Next wallpaper |
| `SUPER + .` | Emoji picker |
| `SUPER + Z` | Clipboard history |
| `SUPER + N` | Notification center |
| `SUPER + Shift + N` | Clear notifications |
| `SUPER + B` | Browser |
| `SUPER + Shift + B` | Reload waybar |
| `SUPER + X` | Color picker |
| `SUPER + I` | WiFi menu |
| `SUPER + O` | Bluetooth menu |
| `XF86AudioRaise/Lower/Mute` | Volume |
| `XF86MonBrightnessUp/Down` | Brightness |
| `XF86AudioPlay/Next/Prev` | Media control |

## Ganti Tema

### Via GUI
```bash
~/.config/hypr/scripts/theme-switcher.sh
```
Atau klik icon palette di waybar.

### Via Command
```bash
~/.config/hypr/scripts/theme-switcher.sh --theme catppuccin
~/.config/hypr/scripts/theme-switcher.sh --random
~/.config/hypr/scripts/theme-switcher.sh --list
```

## Struktur Folder

```
hyprland-rice/
├── install.sh
├── config/
│   ├── hypr/
│   │   ├── hyprland.conf
│   │   ├── hyprlock.conf
│   │   ├── hypridle.conf
│   │   ├── themes/
│   │   │   ├── dark/
│   │   │   ├── catppuccin/
│   │   │   ├── nord/
│   │   │   ├── gruvbox/
│   │   │   ├── dracula/
│   │   │   ├── tokyo-night/
│   │   │   ├── everforest/
│   │   │   ├── rose-pine/
│   │   │   └── current -> (symlink ke tema aktif)
│   │   └── scripts/
│   ├── waybar/
│   ├── wofi/
│   ├── kitty/
│   ├── swaync/
│   ├── wlogout/
│   ├── cava/
│   └── qt6ct/
└── wallpapers/
```

## Dependency

Core:
- hyprland, waybar, wofi, kitty, swaync, wlogout
- hypridle, hyprlock, hyprpicker
- wl-clipboard, grimblast, cliphist
- pamixer, brightnessctl, playerctl
- swww (wallpaper daemon)
- polkit-gnome, gnome-keyring
- xdg-desktop-portal-hyprland, xdg-desktop-portal-gtk
- qt6ct, qt5ct, kvantum
- papirus-icon-theme
- noto-fonts, noto-fonts-cjk, noto-fonts-emoji
- ttf-jetbrains-mono, ttf-font-awesome
- python, python-pywal16
- imagemagick, jq

AUR (optional):
- cava

## License

MIT - Use as you wish.
