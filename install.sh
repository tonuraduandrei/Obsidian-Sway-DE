#!/usr/bin/env bash
set -e

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.config-backup-$(date +%Y%m%d-%H%M%S)"
SKIP_BUILD=false

for arg in "$@"; do
    case "$arg" in
        --skip-swayfx-build) SKIP_BUILD=true ;;
    esac
done

echo -e "\033[1;35m======================================================\033[0m"
echo -e "\033[1;35m   ◈ Installing Obsidian Sway DE (SwayFX Edition)     \033[0m"
echo -e "\033[1;35m======================================================\033[0m"

# 1. Install Distro Packages
if command -v apt >/dev/null 2>&1; then
    echo -e "\033[1;36m[1/6] Installing APT Wayland & Desktop Dependencies...\033[0m"
    sudo apt update
    sudo apt install -y \
        git curl python3 python3-gi python3-pil gir1.2-webkit2-4.1 \
        waybar rofi sway-notification-center cliphist wl-clipboard \
        grim slurp wf-recorder swaybg swayidle swaylock \
        gtklock gtklock-userinfo-module gtklock-powerbar-module gtklock-playerctl-module \
        kitty nemo btop brightnessctl pavucontrol playerctl \
        nwg-displays lxappearance network-manager-gnome bluez \
        xdg-desktop-portal-wlr fonts-jetbrains-mono fonts-font-awesome
elif command -v pacman >/dev/null 2>&1; then
    echo -e "\033[1;36m[1/6] Installing Arch/Pacman Dependencies...\033[0m"
    sudo pacman -S --needed --noconfirm \
        git curl python python-gobject python-pillow webkit2gtk-4.1 \
        waybar rofi-wayland swaync cliphist wl-clipboard \
        grim slurp wf-recorder swaybg swayidle swaylock gtklock \
        kitty nemo btop brightnessctl pavucontrol playerctl \
        nwg-displays lxappearance network-manager-applet bluez bluez-utils \
        xdg-desktop-portal-wlr ttf-jetbrains-mono-nerd otf-font-awesome
elif command -v dnf >/dev/null 2>&1; then
    echo -e "\033[1;36m[1/6] Installing Fedora/DNF Dependencies...\033[0m"
    sudo dnf install -y \
        git curl python3 python3-gobject python3-pillow webkit2gtk4.1 \
        waybar rofi-wayland SwayNotificationCenter cliphist wl-clipboard \
        grim slurp wf-recorder swaybg swayidle swaylock gtklock \
        kitty nemo btop brightnessctl pavucontrol playerctl \
        nwg-displays lxappearance network-manager-applet bluez \
        xdg-desktop-portal-wlr jetbrains-mono-fonts fontawesome-fonts
else
    echo "Unsupported package manager. Please install dependencies manually."
    exit 1
fi

# 2. Build & Install SwayFX 0.6.2 (on Debian/Ubuntu/Mint if not skipped)
if [ "$SKIP_BUILD" = false ] && command -v apt >/dev/null 2>&1; then
    if ! sway --version 2>/dev/null | grep -q "swayfx"; then
        echo -e "\033[1;36m[2/6] Building SwayFX 0.6.2 & SceneFX 0.5...\033[0m"
        BUILD_DEPS=(
            meson ninja-build cmake gcc g++ pkg-config scdoc hwdata
            wayland-protocols libwayland-dev libegl-dev libgles-dev libdrm-dev libgbm-dev
            libinput-dev libxkbcommon-dev libudev-dev libpixman-1-dev libsystemd-dev
            libcap-dev libjson-c-dev libpcre2-dev libcairo2-dev libpango1.0-dev
            libgdk-pixbuf-2.0-dev liblcms2-dev libliftoff-dev libdisplay-info-dev
            libseat-dev xwayland libxcb-composite0-dev libxcb-icccm4-dev
            libxcb-image0-dev libxcb-render0-dev libxcb-xfixes0-dev libxcb-xinput-dev
            libx11-xcb-dev libxcb-res0-dev libxcb-errors-dev libxcb-ewmh-dev
            libxcb-shape0-dev libxcb-randr0-dev libx11-dev libxfixes-dev
        )
        sudo apt install -y "${BUILD_DEPS[@]}"

        TMP_BUILD=$(mktemp -d)
        git clone --depth 1 --branch 0.6.2 https://github.com "$TMP_BUILD/swayfx"
        mkdir -p "$TMP_BUILD/swayfx/subprojects"
        git clone --depth 1 --branch 0.5 https://github.com "$TMP_BUILD/swayfx/subprojects/scenefx"
        git clone --depth 1 --branch 0.20.2 https://freedesktop.org "$TMP_BUILD/swayfx/subprojects/wlroots"

        meson setup "$TMP_BUILD/swayfx/build" "$TMP_BUILD/swayfx" -Dwerror=false
        ninja -C "$TMP_BUILD/swayfx/build"
        sudo ninja -C "$TMP_BUILD/swayfx/build" install
        sudo ldconfig

        rm -rf "$TMP_BUILD"
        sudo apt purge -y "${BUILD_DEPS[@]}" || true
        sudo apt autoremove -y
    else
        echo -e "\033[1;32m[2/6] SwayFX already installed, skipping build.\033[0m"
    fi
else
    echo -e "\033[1;33m[2/6] Skipping SwayFX source build.\033[0m"
fi

# 3. Register Display Manager Session Entry (SDDM / LightDM)
echo -e "\033[1;36m[3/6] Registering Wayland Login Session...\033[0m"
SWAY_BIN=$(command -v sway || echo "/usr/local/bin/sway")
sudo mkdir -p /usr/share/wayland-sessions
sudo tee /usr/share/wayland-sessions/swayfx.desktop > /dev/null << EOS
[Desktop Entry]
Name=Obsidian SwayFX
Comment=AMOLED Black & Neon Purple Wayland Desktop Environment
Exec=$SWAY_BIN
Type=Application
DesktopNames=sway
EOS

# 4. Backup Existing ~/.config Folders
echo -e "\033[1;36m[4/6] Backing up existing configs to $BACKUP_DIR...\033[0m"
mkdir -p "$BACKUP_DIR"
for dir in sway waybar rofi swaync gtklock swaylock kitty welcome; do
    if [ -d "$HOME/.config/$dir" ]; then
        cp -r "$HOME/.config/$dir" "$BACKUP_DIR/"
    fi
done

# 5. Deploy Obsidian Sway DE Configs, Themes & Wallpaper
echo -e "\033[1;36m[5/6] Deploying Obsidian Sway DE configs & assets...\033[0m"
mkdir -p "$HOME/.config" "$HOME/.themes" "$HOME/Pictures" "$HOME/Videos"
cp -r "$REPO_DIR/config/"* "$HOME/.config/"
[ -d "$REPO_DIR/themes/Adwaita-AMOLED" ] && cp -r "$REPO_DIR/themes/Adwaita-AMOLED" "$HOME/.themes/"
[ -f "$REPO_DIR/wallpapers/obsidian-default.png" ] && cp "$REPO_DIR/wallpapers/obsidian-default.png" "$HOME/Pictures/obsidian-default.png"

# Resolve __HOME__ placeholders in gtklock CSS themes & enable First-Boot Welcome
sed -i "s|__HOME__|$HOME|g" "$HOME/.config/gtklock/style.css" "$HOME/.config/gtklock/themes/"*.css
touch "$HOME/.config/welcome/.show_on_startup"

# Ensure all scripts are executable
chmod +x "$HOME/.config/sway/scripts/"*.sh "$HOME/.config/sway/scripts/"*.py 2>/dev/null || true
chmod +x "$HOME/.config/waybar/scripts/"*.sh 2>/dev/null || true
chmod +x "$HOME/.config/rofi/scripts/"*.sh "$HOME/.config/rofi/scripts/"*.py 2>/dev/null || true
chmod +x "$HOME/.config/welcome/welcome.py" 2>/dev/null || true

# 6. Configure D-Bus Notification Ownership & Exclude Mint/Cinnamon Autostart Bloat
echo -e "\033[1;36m[6/6] Configuring D-Bus services & session autostart rules...\033[0m"
systemctl --user stop dunst.service 2>/dev/null || true
systemctl --user mask dunst.service 2>/dev/null || true
rm -f "$HOME/.local/share/dbus-1/services/"*dunst*.service
systemctl --user daemon-reload
systemctl --user enable swaync.service 2>/dev/null || true

mkdir -p "$HOME/.config/autostart"
for app in nemo-desktop mintupdate mintreport cinnamon-screensaver; do
    if [ -f "/etc/xdg/autostart/${app}.desktop" ]; then
        cp "/etc/xdg/autostart/${app}.desktop" "$HOME/.config/autostart/"
        grep -q "NotShowIn=sway;" "$HOME/.config/autostart/${app}.desktop" || \
            echo "NotShowIn=sway;" >> "$HOME/.config/autostart/${app}.desktop"
    fi
done

echo -e "\033[1;32m======================================================\033[0m"
echo -e "\033[1;32m   ✔ Obsidian Sway DE installed successfully!         \033[0m"
echo -e "\033[1;32m   Backup saved to: $BACKUP_DIR                       \033[0m"
echo -e "\033[1;32m   Log out and choose 'Obsidian SwayFX' in SDDM/DM.   \033[0m"
echo -e "\033[1;32m======================================================\033[0m"
