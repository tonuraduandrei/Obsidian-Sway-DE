#!/usr/bin/env bash
set -e

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.config-backup-$(date +%Y%m%d-%H%M%S)"
SKIP_BUILD=false
WITH_GTKLOCK=false
WITH_SDDM_PIXIE=false

for arg in "$@"; do
    case "$arg" in
        --skip-swayfx-build) SKIP_BUILD=true ;;
        --with-gtklock)      WITH_GTKLOCK=true ;;
        --with-sddm-pixie)   WITH_SDDM_PIXIE=true ;;
        --all)               WITH_GTKLOCK=true; WITH_SDDM_PIXIE=true ;;
        --help|-h)
            echo "Usage: ./install.sh [OPTIONS]"
            echo "  --skip-swayfx-build   Skip installing/compiling SwayFX"
            echo "  --with-gtklock        Install/build gtklock & its modules"
            echo "  --with-sddm-pixie     Install SDDM + Pixie login theme"
            echo "  --all                 Install everything (SwayFX + gtklock + SDDM Pixie)"
            exit 0
            ;;
    esac
done

echo -e "\033[1;35m======================================================\033[0m"
echo -e "\033[1;35m   ◈ Installing Obsidian Sway DE (SwayFX Edition)      \033[0m"
echo -e "\033[1;35m======================================================\033[0m"

# Detect Distro Family (Arch, RHEL/Fedora, Debian/Ubuntu)
DISTRO_ID="unknown"
DISTRO_LIKE=""
if [ -f /etc/os-release ]; then
    . /etc/os-release
    DISTRO_ID="${ID:-unknown}"
    DISTRO_LIKE="${ID_LIKE:-}"
fi

PKG_FAMILY="unknown"
if [[ "$DISTRO_ID" =~ ^(debian|ubuntu|linuxmint|pop|elementary|zorin|kali)$ ]] || [[ "$DISTRO_LIKE" =~ (debian|ubuntu) ]] || command -v apt-get >/dev/null 2>&1; then
    PKG_FAMILY="apt"
elif [[ "$DISTRO_ID" =~ ^(arch|manjaro|endeavouros|garuda|cachyos)$ ]] || [[ "$DISTRO_LIKE" =~ arch ]] || command -v pacman >/dev/null 2>&1; then
    PKG_FAMILY="pacman"
elif [[ "$DISTRO_ID" =~ ^(fedora|rhel|centos|rocky|almalinux|nobara)$ ]] || [[ "$DISTRO_LIKE" =~ (fedora|rhel) ]] || command -v dnf >/dev/null 2>&1; then
    PKG_FAMILY="dnf"
else
    echo -e "\033[1;31mError: Unsupported distro ($DISTRO_ID). Supported: Arch, RHEL/Fedora, Debian/Ubuntu.\033[0m"
    exit 1
fi

# 1. Install Core Distro Packages
echo -e "\033[1;36m[1/7] Installing Wayland & Desktop Dependencies ($PKG_FAMILY)...\033[0m"
case "$PKG_FAMILY" in
    apt)
        sudo apt-get update
        sudo apt-get install -y \
            git curl python3 python3-gi python3-cairo python3-pil gir1.2-gtklayershell-0.1 gir1.2-webkit2-4.1 \
            waybar rofi sway-notification-center cliphist wl-clipboard \
            grim slurp wf-recorder swaybg swayidle swaylock \
            kitty nemo btop brightnessctl pavucontrol playerctl \
            nwg-displays lxappearance network-manager-gnome bluez \
            xdg-desktop-portal-wlr fonts-jetbrains-mono fonts-font-awesome
        ;;
    pacman)
        sudo pacman -S --needed --noconfirm \
            git curl python python-gobject python-cairo gtk-layer-shell python-pillow webkit2gtk-4.1 \
            waybar rofi-wayland swaync cliphist wl-clipboard \
            grim slurp wf-recorder swaybg swayidle swaylock \
            kitty nemo btop brightnessctl pavucontrol playerctl \
            nwg-displays lxappearance network-manager-applet bluez bluez-utils \
            xdg-desktop-portal-wlr ttf-jetbrains-mono-nerd otf-font-awesome
        ;;
    dnf)
        sudo dnf install -y \
            git curl python3 python3-gobject python3-cairo gtk-layer-shell python3-pillow webkit2gtk4.1 \
            waybar rofi-wayland SwayNotificationCenter cliphist wl-clipboard \
            grim slurp wf-recorder swaybg swayidle swaylock \
            kitty nemo btop brightnessctl pavucontrol playerctl \
            nwg-displays lxappearance network-manager-applet bluez \
            xdg-desktop-portal-wlr jetbrains-mono-fonts fontawesome-fonts
        ;;
esac

# Optional: Install or Build gtklock if --with-gtklock is passed
build_gtklock_from_source() {
    echo -e "\033[1;36mBuilding gtklock & modules from source...\033[0m"
    TMP_GTK="$(mktemp -d)"
    for repo in gtklock gtklock-userinfo-module gtklock-powerbar-module gtklock-playerctl-module; do
        git clone --depth 1 "https://github.com{repo}.git" "$TMP_GTK/$repo"
        meson setup "$TMP_GTK/$repo/build" "$TMP_GTK/$repo"
        ninja -C "$TMP_GTK/$repo/build"
        sudo ninja -C "$TMP_GTK/$repo/build" install
    done
    sudo ldconfig
    rm -rf "$TMP_GTK"
}

if [ "$WITH_GTKLOCK" = true ]; then
    echo -e "\033[1;36mInstalling gtklock (--with-gtklock)...\033[0m"
    case "$PKG_FAMILY" in
        apt)
            sudo apt-get install -y gtklock gtklock-userinfo-module gtklock-powerbar-module gtklock-playerctl-module
            ;;
        pacman)
            if command -v yay >/dev/null 2>&1; then
                yay -S --needed --noconfirm gtklock gtklock-userinfo-module gtklock-powerbar-module gtklock-playerctl-module
            elif command -v paru >/dev/null 2>&1; then
                paru -S --needed --noconfirm gtklock gtklock-userinfo-module gtklock-powerbar-module gtklock-playerctl-module
            else
                build_gtklock_from_source
            fi
            ;;
        dnf)
            sudo dnf install -y gtklock || build_gtklock_from_source
            ;;
    esac
fi

# Helper function to compile SwayFX 0.6.2 from source on Debian/Ubuntu
build_swayfx_from_source() {
    echo -e "\033[1;36m[2/7] Building SwayFX 0.6.2 & SceneFX 0.5 from source...\033[0m"
    BUILD_DEPS=(
        meson ninja-build cmake gcc g++ pkg-config scdoc hwdata
        wayland-protocols libwayland-dev libegl-dev libgles-dev
        libdrm-dev libgbm-dev libinput-dev libxkbcommon-dev libudev-dev
        libpixman-1-dev libsystemd-dev libcap-dev libjson-c-dev libpcre2-dev
        libcairo2-dev libpango1.0-dev libgdk-pixbuf-2.0-dev liblcms2-dev
        libliftoff-dev libdisplay-info-dev libseat-dev xwayland
        libxcb-composite0-dev libxcb-icccm4-dev libxcb-image0-dev
        libxcb-render0-dev libxcb-xfixes0-dev libxcb-xinput-dev
        libx11-xcb-dev libxcb-res0-dev libxcb-errors-dev libxcb-ewmh-dev
        libxcb-shape0-dev libxcb-randr0-dev libx11-dev libxfixes-dev
    )
    sudo apt-get install -y "${BUILD_DEPS[@]}"

    TMP_BUILD="$(mktemp -d)"
    git clone --depth 1 --branch 0.6.2 https://github.com "$TMP_BUILD/swayfx"
    mkdir -p "$TMP_BUILD/swayfx/subprojects"
    git clone --depth 1 --branch 0.5 https://github.com "$TMP_BUILD/swayfx/subprojects/scenefx"
    git clone --depth 1 --branch 0.20.2 https://freedesktop.org "$TMP_BUILD/swayfx/subprojects/wlroots"

    meson setup "$TMP_BUILD/swayfx/build" "$TMP_BUILD/swayfx" -Dwerror=false
    ninja -C "$TMP_BUILD/swayfx/build"
    sudo ninja -C "$TMP_BUILD/swayfx/build" install
    sudo ldconfig
    rm -rf "$TMP_BUILD"

    sudo apt-get purge -y "${BUILD_DEPS[@]}" || true
    sudo apt-get autoremove -y
}

# 2. Install or Build SwayFX
if [ "$SKIP_BUILD" = false ]; then
    if sway --version 2>/dev/null | grep -qi "swayfx"; then
        echo -e "\033[1;32m[2/7] SwayFX already installed, skipping.\033[0m"
    else
        case "$PKG_FAMILY" in
            pacman)
                echo -e "\033[1;36m[2/7] Installing SwayFX via AUR helper...\033[0m"
                if command -v yay >/dev/null 2>&1; then
                    yay -S --needed --noconfirm swayfx
                elif command -v paru >/dev/null 2>&1; then
                    paru -S --needed --noconfirm swayfx
                else
                    echo -e "\033[1;33mNo AUR helper (yay/paru) found. Install 'swayfx' from AUR manually or re-run with yay/paru.\033[0m"
                fi
                ;;
            dnf)
                echo -e "\033[1;36m[2/7] Installing SwayFX via Fedora Copr...\033[0m"
                sudo dnf copr enable -y swayfx/swayfx
                sudo dnf swap -y sway swayfx || sudo dnf install -y swayfx
                ;;
            apt)
                build_swayfx_from_source
                ;;
        esac
    fi
else
    echo -e "\033[1;33m[2/7] Skipping SwayFX installation/build (--skip-swayfx-build).\033[0m"
fi

# 3. Register Display Manager Session Entry (SDDM / LightDM / GDM)
echo -e "\033[1;36m[3/7] Registering Wayland Login Session...\033[0m"
SWAY_BIN="$(command -v sway || echo /usr/local/bin/sway)"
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
echo -e "\033[1;36m[4/7] Backing up existing configs to $BACKUP_DIR...\033[0m"
mkdir -p "$BACKUP_DIR"
for dir in sway waybar rofi swaync gtklock swaylock kitty welcome; do
    if [ -d "$HOME/.config/$dir" ]; then
        cp -r "$HOME/.config/$dir" "$BACKUP_DIR/"
    fi
done

# 5. Deploy Obsidian Sway DE Configs, Themes & Wallpaper
echo -e "\033[1;36m[5/7] Deploying Obsidian Sway DE configs & assets...\033[0m"
mkdir -p "$HOME/.config" "$HOME/.themes" "$HOME/Pictures" "$HOME/Videos"
cp -r "$REPO_DIR/config/"* "$HOME/.config/"
[ -d "$REPO_DIR/themes/Adwaita-AMOLED" ] && cp -r "$REPO_DIR/themes/Adwaita-AMOLED" "$HOME/.themes/"
[ -f "$REPO_DIR/wallpapers/obsidian-default.png" ] && cp "$REPO_DIR/wallpapers/obsidian-default.png" "$HOME/Pictures/obsidian-default.png"

# Resolve HOME placeholders in gtklock CSS themes & enable First-Boot Welcome
if [ -f "$HOME/.config/gtklock/style.css" ]; then
    sed -i "s|HOME|$HOME|g" "$HOME/.config/gtklock/style.css"
fi
for css_file in "$HOME/.config/gtklock/themes/"*.css; do
    [ -f "$css_file" ] && sed -i "s|HOME|$HOME|g" "$css_file"
done
mkdir -p "$HOME/.config/welcome"
touch "$HOME/.config/welcome/.show_on_startup"

# Ensure all scripts are executable
chmod +x "$HOME/.config/sway/scripts/"*.sh "$HOME/.config/sway/scripts/"*.py 2>/dev/null || true
chmod +x "$HOME/.config/waybar/scripts/"*.sh "$HOME/.config/waybar/scripts/"*.py 2>/dev/null || true
chmod +x "$HOME/.config/rofi/scripts/".sh "$HOME/.config/rofi/scripts/".py 2>/dev/null || true
chmod +x "$HOME/.config/welcome/welcome.py" 2>/dev/null || true

#6. Configure D-Bus Notification Ownership & Exclude Desktop Autostart Bloat

echo -e "\033[1;36m[6/7] Configuring D-Bus services & session autostart rules...\033[0m"
systemctl --user stop dunst.service 2>/dev/null || true
systemctl --user mask dunst.service 2>/dev/null || true
rm -f "$HOME/.local/share/dbus-1/services/"dunst.service
systemctl --user daemon-reload
systemctl --user enable swaync.service 2>/dev/null || true
mkdir -p "$HOME/.config/autostart"
for app in nemo-desktop mintupdate mintreport cinnamon-screensaver; do
if [ -f "/etc/xdg/autostart/${app}.desktop" ]; then
cp "/etc/xdg/autostart/${app}.desktop" "$HOME/.config/autostart/"
grep -q "NotShowIn=sway;" "$HOME/.config/autostart/${app}.desktop" || 
echo "NotShowIn=sway;" >> "$HOME/.config/autostart/${app}.desktop"
fi
done

#7. Configure Passwordless Battery Charge Threshold & Boot Persistence

echo -e "\033[1;36m[7/7] Configuring battery charge limit permissions & persistence...\033[0m"
TARGET_USER="${SUDO_USER:-$USER}"
TARGET_GROUP="$(id -gn "$TARGET_USER")"

#Writable state file defaulting to 80%

echo "80" | sudo tee /etc/obsidian-battery-limit >/dev/null
sudo chown "root:$TARGET_GROUP" /etc/obsidian-battery-limit
sudo chmod 664 /etc/obsidian-battery-limit

#Udev rule for passwordless runtime toggling

sudo mkdir -p /etc/udev/rules.d
cat << EOF | sudo tee /etc/udev/rules.d/99-obsidian-battery.rules >/dev/null
ACTION=="add|change", SUBSYSTEM=="power_supply", RUN+="/bin/sh -c 'chgrp $TARGET_GROUP /sys/class/power_supply/BAT*/charge_control_end_threshold 2>/dev/null; chmod g+w /sys/class/power_supply/BAT*/charge_control_end_threshold 2>/dev/null'"
EOF
sudo udevadm control --reload-rules
sudo udevadm trigger --subsystem-match=power_supply

#Systemd service to reapply saved limit on boot and wake from sleep

cat << 'EOF' | sudo tee /etc/systemd/system/obsidian-battery-limit.service >/dev/null
[Unit]
Description=Restore Obsidian Battery Charge Threshold
After=multi-user.target suspend.target hibernate.target hybrid-sleep.target suspend-then-hibernate.target
[Service]
Type=oneshot
ExecStart=/bin/sh -c 'LIMIT=$(cat /etc/obsidian-battery-limit 2>/dev/null || echo 80); for f in /sys/class/power_supply/BAT*/charge_control_end_threshold; do [ -f "$f" ] && echo "$LIMIT" > "$f"; done'
[Install]
WantedBy=multi-user.target suspend.target hibernate.target hybrid-sleep.target suspend-then-hibernate.target
EOF
sudo systemctl daemon-reload
sudo systemctl enable --now obsidian-battery-limit.service

#Optional: Install SDDM + Pixie Login Theme (--with-sddm-pixie)

if [ "$WITH_SDDM_PIXIE" = true ]; then
echo -e "\033[1;36mInstalling SDDM and Pixie theme (--with-sddm-pixie)...\033[0m"
case "$PKG_FAMILY" in
apt)
sudo apt-get install -y sddm git
sudo apt-get install -y qml6-module-qtquick-controls qml6-module-qtquick-layouts 
qml6-module-qtquick-effects qml6-module-qt5compat-graphicaleffects 
libqt6svg6 2>/dev/null || true
;;
pacman)
sudo pacman -S --needed --noconfirm sddm qt6-svg qt6-declarative qt6-5compat git
;;
dnf)
sudo dnf install -y sddm qt6-qtsvg qt6-qtdeclarative qt6-qt5compat git
;;
esac
for dm in lightdm gdm gdm3 lxdm; do
if systemctl is-enabled "$dm" >/dev/null 2>&1; then
sudo systemctl disable "$dm" 2>/dev/null || true
fi
done
sudo systemctl enable -f sddm.service 2>/dev/null || true
sudo systemctl set-default graphical.target 2>/dev/null || true
PIXIE_TMP=$(mktemp -d)
PIXIE_BRANCH="main"
if [ "$PKG_FAMILY" = "apt" ] && ! apt-cache show qml6-module-qtquick-controls >/dev/null 2>&1; then
PIXIE_BRANCH="qt5"
sudo apt-get install -y qml-module-qtgraphicaleffects qml-module-qtquick-controls2 libqt5svg5 2>/dev/null || true
fi
if git clone --depth 1 -b "$PIXIE_BRANCH" https://github.com/xCaptaiN09/pixie-sddm.git "$PIXIE_TMP/pixie-sddm"; then
sudo mkdir -p /usr/share/sddm/themes
sudo rm -rf /usr/share/sddm/themes/pixie
sudo cp -r "$PIXIE_TMP/pixie-sddm" /usr/share/sddm/themes/pixie
sudo rm -rf /usr/share/sddm/themes/pixie/.git
if [ -f "$REPO_DIR/config/sway/obsidian-default.png" ] && [ -f /usr/share/sddm/themes/pixie/theme.conf ]; then
sudo cp "$REPO_DIR/config/sway/obsidian-default.png" /usr/share/sddm/themes/pixie/assets/obsidian-wallpaper.png 2>/dev/null || true
sudo sed -i -E 's|^background=.*|background=assets/obsidian-wallpaper.png|I' /usr/share/sddm/themes/pixie/theme.conf 2>/dev/null || true
sudo sed -i -E 's|^accentColor=.*|accentColor=#9D4EDD|' /usr/share/sddm/themes/pixie/theme.conf 2>/dev/null || true
sudo sed -i -E 's|^autoColor=.*|autoColor=false|' /usr/share/sddm/themes/pixie/theme.conf 2>/dev/null || true
sudo sed -i -E 's|^backgroundColor=.*|backgroundColor=#080510|' /usr/share/sddm/themes/pixie/theme.conf 2>/dev/null || true
sudo sed -i -E 's|^textColor=.*|textColor=#F3E8FF|' /usr/share/sddm/themes/pixie/theme.conf 2>/dev/null || true
fi
sudo mkdir -p /etc/sddm.conf.d
printf "[Theme]\nCurrent=pixie\n" | sudo tee /etc/sddm.conf.d/10-pixie.conf >/dev/null
printf "[General]\nInputMethod=\n" | sudo tee /etc/sddm.conf.d/20-disable-vkeyboard.conf >/dev/null
AVATAR_SRC=""
for candidate in "$HOME/Desktop/.face" "$HOME/.face" "$HOME/.face.icon"; do
[ -f "$candidate" ] && AVATAR_SRC="$candidate" && break
done
if [ -n "$AVATAR_SRC" ]; then
sudo mkdir -p /usr/share/sddm/faces
sudo cp "$AVATAR_SRC" "/usr/share/sddm/faces/$USER.face.icon"
sudo cp "$AVATAR_SRC" /usr/share/sddm/themes/pixie/assets/avatar.jpg && sudo chmod 644 "/usr/share/sddm/faces/$USER.face.icon" /usr/share/sddm/themes/pixie/assets/avatar.jpg
rm -f "$HOME/.face" "$HOME/.face.icon"
fi
echo -e "\033[1;32m✔ Pixie SDDM theme ($PIXIE_BRANCH) installed and enabled.\033[0m"
else
echo -e "\033[1;33mWarning: Failed to clone pixie-sddm. Check your network connection.\033[0m"
fi
rm -rf "$PIXIE_TMP"
fi
echo -e "\033[1;32m======================================================\033[0m"
echo -e "\033[1;32m   ✔ Obsidian Sway DE installed successfully!         \033[0m"
echo -e "\033[1;32m   Backup saved to: $BACKUP_DIR                       \033[0m"
echo -e "\033[1;32m   Log out and choose Obsidian SwayFX in SDDM/DM.     \033[0m"
echo -e "\033[1;32m======================================================\033[0m"
