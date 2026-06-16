#!/bin/bash
# ============================================================
# Hyprland Minimal Modern Rice Installer
# Inspired by Archcraft Premium
# ============================================================
set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

DOTDIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="$HOME/.config"
BACKUP_DIR="$HOME/.config/backup-hyprland-$(date +%Y%m%d-%H%M%S)"

# ----------------------------------------------------------
# Helper Functions
# ----------------------------------------------------------
print_header() {
    echo -e "${CYAN}"
    echo "╔══════════════════════════════════════════════════════════╗"
    echo "║     Hyprland Minimal Modern Rice Installer               ║"
    echo "║     Inspired by Archcraft Premium Style                  ║"
    echo "╚══════════════════════════════════════════════════════════╝"
    echo -e "${NC}"
}

# ----------------------------------------------------------
# Ask install mode
# ----------------------------------------------------------
ask_install_mode() {
    echo -e "${CYAN}"
    echo "Pilih mode install:"
    echo -e "${YELLOW}  1)${NC} Clean install  - Hapus config lama, install baru"
    echo -e "${YELLOW}  2)${NC} Backup & install - Backup config lama, install baru"
    echo -e "${YELLOW}  3)${NC} Cancel - Batal"
    echo -e "${NC}"
    read -rp "Pilih [1/2/3]: " choice
    case "$choice" in
        1)
            info "Mode: CLEAN INSTALL"
            warn "Config lama akan DIHAPUS tanpa backup!"
            read -rp "Yakin? [y/N]: " confirm
            if [[ "$confirm" =~ ^[Yy]$ ]]; then
                CLEAN_INSTALL=1
                audit_packages
                uninstall_prompt
            else
                info "Dibatalkan."
                exit 0
            fi
            ;;
        2)
            info "Mode: BACKUP & INSTALL"
            CLEAN_INSTALL=0
            audit_packages
            ;;
        3)
            info "Dibatalkan."
            exit 0
            ;;
        *)
            info "Pilihan tidak valid, default ke Backup & Install"
            CLEAN_INSTALL=0
            audit_packages
            ;;
    esac
}

# ----------------------------------------------------------
# Package audit
# ----------------------------------------------------------
audit_packages() {
    echo -e "${CYAN}"
    echo "╔══════════════════════════════════════════════════════════╗"
    echo "║           AUDIT PAKET YANG TERINSTALL                    ║"
    echo "╚══════════════════════════════════════════════════════════╝"
    echo -e "${NC}"

    local pkgs=(
        "hyprland:Window Manager"
        "waybar:Status Bar"
        "wofi:Application Launcher"
        "kitty:Terminal"
        "swaync:Notification Daemon"
        "wlogout:Logout Menu"
        "hypridle:Idle Manager"
        "hyprlock:Screen Lock"
        "hyprpicker:Color Picker"
        "wl-clipboard:Clipboard"
        "grimblast:Screenshot"
        "cliphist:Clipboard History"
        "pamixer:Volume Control"
        "brightnessctl:Brightness Control"
        "playerctl:Media Control"
        "swww:Wallpaper Daemon"
        "polkit-gnome:Policy Kit"
        "gnome-keyring:Keyring"
        "xdg-desktop-portal-hyprland:Portal"
        "xdg-desktop-portal-gtk:Portal GTK"
        "qt6ct:Qt6 Config"
        "qt5ct:Qt5 Config"
        "kvantum:Kvantum Theme"
        "papirus-icon-theme:Icon Theme"
        "noto-fonts:Fonts"
        "noto-fonts-cjk:Fonts CJK"
        "noto-fonts-emoji:Fonts Emoji"
        "ttf-jetbrains-mono:JetBrains Font"
        "ttf-font-awesome:Font Awesome"
        "python:Python"
        "python-pywal16:Pywal"
        "imagemagick:Image Tools"
        "jq:JSON Parser"
        "cava:Audio Visualizer"
    )

    local installed=()
    local not_installed=()

    for entry in "${pkgs[@]}"; do
        IFS=':' read -r pkg desc <<< "$entry"
        if pacman -Q "$pkg" &>/dev/null; then
            installed+=("${GREEN}✓${NC} ${pkg} (${desc})")
        else
            not_installed+=("${RED}✗${NC} ${pkg} (${desc})")
        fi
    done

    echo -e "${YELLOW}Sudah terinstall:${NC}"
    for item in "${installed[@]}"; do
        echo "  $item"
    done

    echo ""
    echo -e "${YELLOW}Belum terinstall:${NC}"
    for item in "${not_installed[@]}"; do
        echo "  $item"
    done

    echo ""
    echo -e "${YELLOW}Config di ~/.config:${NC}"
    for dir in hypr waybar wofi kitty swaync wlogout cava qt6ct qt5ct kvantum; do
        if [ -e "$HOME/.config/$dir" ]; then
            echo -e "  ${GREEN}✓${NC} ~/.config/$dir"
        fi
    done

    echo ""
    echo -e "${YELLOW}Binary yang mungkin conflict:${NC}"
    for bin in wofi-emoji rofi-wayland dmenu-wl dmenu-wl_run; do
        if command -v "$bin" &>/dev/null; then
            echo -e "  ${YELLOW}!${NC} $bin di $(command -v "$bin")"
        fi
    done

    echo ""
    read -rp "Lanjutkan install? [Y/n]: " confirm
    if [[ "$confirm" =~ ^[Nn]$ ]]; then
        info "Dibatalkan."
        exit 0
    fi
}

# ----------------------------------------------------------
# Uninstall prompt
# ----------------------------------------------------------
uninstall_prompt() {
    echo -e "${CYAN}"
    echo "Hapus paket yang tidak diperlukan?"
    echo -e "${NC}"
    echo "Pilihan:"
    echo -e "  ${YELLOW}1)${NC} Tampilkan saja"
    echo -e "  ${YELLOW}2)${NC} Hapus paket conflict (rofi, dunst, etc.)"
    echo -e "  ${YELLOW}3)${NC} Skip"
    read -rp "Pilih [1/2/3]: " choice
    case "$choice" in
        1)
            info "Mode: Tampilkan saja"
            ;;
        2)
            info "Mencari paket conflict..."
            local conflict_pkgs=("rofi" "rofi-wayland" "dunst" "mako" "fnott" "tofi" "fuzzel" "bemenu" "wmenu")
            for pkg in "${conflict_pkgs[@]}"; do
                if pacman -Q "$pkg" &>/dev/null; then
                    warn "Menghapus $pkg..."
                    sudo pacman -Rns --noconfirm "$pkg" 2>/dev/null || true
                fi
            done
            ok "Paket conflict dibersihkan"
            ;;
        3)
            info "Skip"
            ;;
        *)
            info "Pilihan tidak valid, skip"
            ;;
    esac
}

# ----------------------------------------------------------
# Check Hyprland version
# ----------------------------------------------------------
info "Mengecek versi Hyprland..."
HYPR_VER=$(hyprland --version 2>/dev/null | head -n1 || echo "unknown")
info "Hyprland version: $HYPR_VER"

# Detect if v0.55+ (Lua config)
if echo "$HYPR_VER" | grep -qE "0\.5[5-9]|0\.[6-9]|^[1-9]"; then
    warn "Hyprland v0.55+ terdeteksi. Config sekarang pakai Lua (.lua), bukan .conf"
    warn "Config .conf ini untuk v0.53-0.54. Untuk v0.55+, perlu konversi manual ke .lua"
    warn "Lihat: https://wiki.hypr.land/Configuring/Start/"
fi


info() { echo -e "${BLUE}[INFO]${NC} $1"; }
ok()   { echo -e "${GREEN}[OK]${NC} $1"; }
warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
err()  { echo -e "${RED}[ERR]${NC} $1"; }

# ----------------------------------------------------------
# Check if command exists
# ----------------------------------------------------------
cmd_exists() { command -v "$1" >/dev/null 2>&1; }

# ----------------------------------------------------------
# Install package if not installed (Arch-based)
# ----------------------------------------------------------
install_pkg() {
    local pkg="$1"
    if pacman -Q "$pkg" &>/dev/null; then
        ok "$pkg sudah terinstall, skip..."
        return 0
    fi
    info "Menginstall $pkg ..."
    if sudo pacman -S --noconfirm --needed "$pkg" 2>/dev/null; then
        ok "$pkg berhasil diinstall"
    else
        warn "Gagal install $pkg (mungkin dari AUR?)"
    fi
}

# ----------------------------------------------------------
# Install AUR helper if needed
# ----------------------------------------------------------
install_aur_pkg() {
    local pkg="$1"
    if pacman -Q "$pkg" &>/dev/null; then
        ok "$pkg (AUR) sudah terinstall, skip..."
        return 0
    fi
    info "Menginstall $pkg dari AUR ..."
    if cmd_exists yay; then
        yay -S --noconfirm "$pkg" || warn "Gagal install $pkg via yay"
    elif cmd_exists paru; then
        paru -S --noconfirm "$pkg" || warn "Gagal install $pkg via paru"
    else
        warn "Tidak ada AUR helper (yay/paru). Skip $pkg"
    fi
}

# ----------------------------------------------------------
# Backup existing config
# ----------------------------------------------------------
backup_config() {
    local target="$1"
    if [ -e "$target" ] || [ -L "$target" ]; then
        mkdir -p "$BACKUP_DIR"
        mv "$target" "$BACKUP_DIR/"
        ok "Backup: $(basename "$target") → $BACKUP_DIR"
    fi
}

# ----------------------------------------------------------
# Symlink with backup
# ----------------------------------------------------------
copy_config() {
    local src="$1"
    local dst="$2"
    if [ "$CLEAN_INSTALL" = "1" ]; then
        rm -rf "$dst"
    fi
    backup_config "$dst"
    rm -rf "$dst"
    if [ -d "$src" ]; then
        cp -r "$src" "$dst"
    else
        cp "$src" "$dst"
    fi
    ok "Copied: $(basename "$src") → $dst"
}

# ----------------------------------------------------------
# Main
# ----------------------------------------------------------
print_header

# 0. Pilih mode
ask_install_mode

# 1. Detect distro
if [ -f /etc/arch-release ]; then
    info "Distro detected: Arch Linux"
    PKG_MANAGER="pacman"
else
    warn "Distro bukan Arch. Install manual package diperlukan."
    PKG_MANAGER="none"
fi

# 2. Install dependencies
info "Mengecek dependencies..."

CORE_PKGS=(
    hyprland waybar wofi kitty swaync wlogout
    wl-clipboard grimblast hyprpicker hypridle hyprlock
    pamixer brightnessctl playerctl
    polkit-gnome gnome-keyring
    xdg-desktop-portal-hyprland xdg-desktop-portal-gtk
    qt6ct qt5ct kvantum
    papirus-icon-theme
    noto-fonts noto-fonts-cjk noto-fonts-emoji
    ttf-jetbrains-mono ttf-font-awesome
    python python-pywal16
    imagemagick jq
    swww
)

AUR_PKGS=(
    cava
)

for pkg in "${CORE_PKGS[@]}"; do
    install_pkg "$pkg"
done

for pkg in "${AUR_PKGS[@]}"; do
    install_aur_pkg "$pkg"
done

# 3. Create config directories
info "Membuat struktur config..."
mkdir -p "$CONFIG_DIR"

# 4. Link all configs
info "Menyalink konfigurasi..."

copy_config "$DOTDIR/config/hypr"      "$CONFIG_DIR/hypr"
copy_config "$DOTDIR/config/waybar"    "$CONFIG_DIR/waybar"
copy_config "$DOTDIR/config/wofi"      "$CONFIG_DIR/wofi"
copy_config "$DOTDIR/config/kitty"     "$CONFIG_DIR/kitty"
copy_config "$DOTDIR/config/swaync"    "$CONFIG_DIR/swaync"
copy_config "$DOTDIR/config/wlogout"   "$CONFIG_DIR/wlogout"
copy_config "$DOTDIR/config/cava"      "$CONFIG_DIR/cava"
copy_config "$DOTDIR/config/qt6ct"     "$CONFIG_DIR/qt6ct"

# 5. Wallpapers
info "Menyalin wallpaper..."
mkdir -p "$HOME/wallpapers"
cp -r "$DOTDIR/wallpapers/"* "$HOME/wallpapers/" 2>/dev/null || true

# 6. Set default theme
info "Set tema default..."
"$CONFIG_DIR/hypr/scripts/theme-switcher.sh" --theme dark

# 7. Post-install message
echo -e "${GREEN}"
echo "╔══════════════════════════════════════════════════════════╗"
echo "║              INSTALLASI SELESAI!                         ║"
echo "╠══════════════════════════════════════════════════════════╣"
echo "║  Keybinds Penting:                                       ║"
echo "║    SUPER + Enter    → Terminal (kitty)                   ║"
echo "║    SUPER + Q        → Tutup window                       ║"
echo "║    SUPER + M        → Exit Hyprland                    ║"
echo "║    SUPER + Space    → Toggle floating                    ║"
echo "║    SUPER + D        → App launcher (wofi)                ║"
echo "║    SUPER + Shift + D→ Run menu (wofi)                    ║"
echo "║    SUPER + E        → File manager                       ║"
echo "║    SUPER + T        → Toggle split                     ║"
echo "║    SUPER + F        → Fullscreen                       ║"
echo "║    SUPER + 1-0      → Workspace 1-10                   ║"
echo "║    SUPER + Shift+1-0→ Move to workspace                ║"
echo "║    SUPER + S        → Special workspace (scratchpad)     ║"
echo "║    SUPER + Tab      → Switch window                      ║"
echo "║    SUPER + P        → Color picker                       ║"
echo "║    SUPER + Shift + R→ Theme switcher                   ║"
echo "║    SUPER + Shift + B→ Waybar reload                    ║"
echo "║    SUPER + L        → Lock screen (hyprlock)             ║"
echo "║    SUPER + Shift + E→ Logout menu (wlogout)             ║"
echo "║    Print            → Screenshot (grimblast)             ║"
echo "║    SUPER + Print    → Screenshot area                    ║"
echo "║    SUPER + V        → Clipboard history                  ║"
echo "║    SUPER + .        → Emoji picker                       ║"
echo "║    SUPER + [ / ]    → Prev/Next wallpaper                ║"
echo "║    SUPER + Shift + W→ Random wallpaper                   ║"
echo "║                                                          ║"
echo "║  Theme:                                                  ║"
echo "║    Klik icon palette di waybar atau SUPER+Shift+R        ║"
echo "║    untuk ganti tema (dark, catppuccin, nord, gruvbox)    ║"
echo "║                                                          ║"
echo "║  Backup config lama ada di:                              ║"
echo "║    $BACKUP_DIR"
echo "╚══════════════════════════════════════════════════════════╝"
echo -e "${NC}"

info "Semua config di-copy (bukan symlink) untuk compatibility VMWare/HGFS."
    info "Logout dan login ke Hyprland untuk mulai!"
