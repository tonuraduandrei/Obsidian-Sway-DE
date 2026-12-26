#!/usr/bin/env bash
set -e

REMOVE_SWAYFX=false
REMOVE_GTKLOCK=false
REMOVE_SDDM_PIXIE=false

for arg in "$@"; do
    case "$arg" in
        --remove-swayfx)     REMOVE_SWAYFX=true ;;
        --remove-sddm-pixie) REMOVE_SDDM_PIXIE=true ;;
        --remove-gtklock)    REMOVE_GTKLOCK=true ;;
        --all)
            REMOVE_GTKLOCK=true
            REMOVE_SWAYFX=true
            REMOVE_SDDM_PIXIE=true
            ;;
        --help|-h)
            echo "Usage: ./uninstall.sh [OPTIONS]"
            echo "  --remove-swayfx      Remove SwayFX & SceneFX packages or compiled binaries"
            echo "  --remove-gtklock     Remove gtklock & modules (packages or compiled binaries)"
            echo "  --remove-sddm-pixie  Remove Pixie SDDM theme & restore previous display manager"
            echo "  --all                Full cleanup (SwayFX + gtklock + SDDM Pixie)"
            exit 0
            ;;
    esac
done

echo -e "\033[1;35m======================================================\033[0m"
echo -e "\033[1;35m   ◈ Uninstalling Obsidian Sway DE                    \033[0m"
echo -e "\033[1;35m======================================================\033[0m"

# Detect Package Manager Family (Arch, RHEL/Fedora, Debian/Ubuntu)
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
fi

# 1. Remove Obsidian Sway DE Configs, Themes & Default Wallpaper
echo -e "\033[1;36m[1/4] Removing Obsidian Sway DE configurations & assets...\033[0m"
for dir in sway waybar rofi swaync gtklock swaylock kitty welcome; do
    rm -rf "$HOME/.config/$dir"
done
rm -rf "$HOME/.themes/Adwaita-AMOLED"
rm -f "$HOME/Pictures/obsidian-default.png"

# 2. Restore Most Recent ~/.config-backup-<timestamp>
LATEST_BACKUP=$(ls -dt "$HOME"/.config-backup-* 2>/dev/null | head -n 1 || true)
if [ -n "$LATEST_BACKUP" ] && [ -d "$LATEST_BACKUP" ]; then
    echo -e "\033[1;36m[2/4] Restoring backup from $LATEST_BACKUP...\033[0m"
    cp -r "$LATEST_BACKUP/"* "$HOME/.config/" 2>/dev/null || true
else
    echo -e "\033[1;33m[2/4] No ~/.config-backup-* directory found to restore.\033[0m"
fi

# 3. Restore D-Bus Notification Daemon & Autostart Files
echo -e "\033[1;36m[3/4] Restoring D-Bus notification & autostart defaults...\033[0m"
systemctl --user disable --now swaync.service 2>/dev/null || true
systemctl --user unmask dunst.service 2>/dev/null || true
systemctl --user daemon-reload

rm -f "$HOME/.config/autostart/nemo-desktop.desktop" \
      "$HOME/.config/autostart/mintupdate.desktop" \
      "$HOME/.config/autostart/mintreport.desktop" \
      "$HOME/.config/autostart/cinnamon-screensaver.desktop"

# 4. Remove System Hooks (Battery Service/Udev), Session Entry & Optional Packages
echo -e "\033[1;36m[4/4] Cleaning up system services, udev rules & session entries...\033[0m"

# Clean up Battery Charge Threshold service, udev rule, and state file (restore 100% default)
sudo systemctl disable --now obsidian-battery-limit.service 2>/dev/null || true
sudo rm -f /etc/systemd/system/obsidian-battery-limit.service \
           /etc/udev/rules.d/99-obsidian-battery.rules \
           /etc/obsidian-battery-limit
sudo systemctl daemon-reload
sudo udevadm control --reload-rules 2>/dev/null || true
for f in /sys/class/power_supply/BAT*/charge_control_end_threshold; do
    [ -f "$f" ] && echo "100" | sudo tee "$f" >/dev/null 2>&1 || true
done

sudo rm -f /usr/share/wayland-sessions/swayfx.desktop

if [ "$REMOVE_GTKLOCK" = true ]; then
    echo -e "\033[1;33mRemoving gtklock & modules...\033[0m"
    case "$PKG_FAMILY" in
        apt)
            sudo apt-get purge -y gtklock gtklock-userinfo-module gtklock-powerbar-module gtklock-playerctl-module 2>/dev/null || true
            sudo apt-get autoremove -y 2>/dev/null || true
            ;;
        pacman)
            sudo pacman -Rns --noconfirm gtklock gtklock-userinfo-module gtklock-powerbar-module gtklock-playerctl-module 2>/dev/null || true
            ;;
        dnf)
            sudo dnf remove -y gtklock 2>/dev/null || true
            ;;
    esac
    sudo rm -f /usr/local/bin/gtklock
    sudo rm -rf /usr/local/lib/gtklock /usr/local/lib/*/gtklock
    sudo ldconfig
fi

if [ "$REMOVE_SWAYFX" = true ]; then
    echo -e "\033[1;33mRemoving SwayFX & SceneFX...\033[0m"
    case "$PKG_FAMILY" in
        pacman)
            sudo pacman -Rns --noconfirm swayfx scenefx 2>/dev/null || true
            ;;
        dnf)
            sudo dnf remove -y swayfx 2>/dev/null || true
            sudo dnf copr disable -y swayfx/swayfx 2>/dev/null || true
            ;;
    esac
    sudo rm -f /usr/local/bin/sway /usr/local/bin/swaymsg /usr/local/bin/swaynag \
               /usr/local/lib/x86_64-linux-gnu/libscenefx* \
               /usr/local/lib/aarch64-linux-gnu/libscenefx* \
               /usr/local/lib/libscenefx*
    sudo rm -rf /usr/local/etc/sway /usr/local/include/scenefx /usr/local/share/wayland-sessions/sway.desktop
    sudo ldconfig
fi

if [ "$REMOVE_SDDM_PIXIE" = true ]; then
    echo -e "\033[1;33mRemoving Pixie SDDM theme...\033[0m"
    sudo rm -f /etc/sddm.conf.d/10-pixie.conf /etc/sddm.conf.d/20-disable-vkeyboard.conf "/usr/share/sddm/faces/$USER.face.icon"
    sudo rm -rf /usr/share/sddm/themes/pixie
    for dm in lightdm gdm gdm3 lxdm; do
        if systemctl list-unit-files "${dm}.service" >/dev/null 2>&1; then
            sudo systemctl disable sddm.service 2>/dev/null || true
            sudo systemctl enable "${dm}.service" 2>/dev/null || true
            echo "  Switched display manager back to $dm"
            break
        fi
    done
fi

echo -e "\033[1;32m======================================================\033[0m"
echo -e "\033[1;32m   ✔ Obsidian Sway DE uninstalled cleanly!            \033[0m"
echo -e "\033[1;32m======================================================\033[0m"

