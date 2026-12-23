#!/usr/bin/env bash
set -e

REMOVE_SWAYFX=false
for arg in "$@"; do
    case "$arg" in
        --remove-swayfx) REMOVE_SWAYFX=true ;;
    esac
done

echo -e "\033[1;35m======================================================\033[0m"
echo -e "\033[1;35m   ◈ Uninstalling Obsidian Sway DE                    \033[0m"
echo -e "\033[1;35m======================================================\033[0m"

# 1. Remove Obsidian Sway DE Configs
echo -e "\033[1;36m[1/4] Removing Obsidian Sway DE configurations...\033[0m"
for dir in sway waybar rofi swaync gtklock swaylock kitty welcome; do
    rm -rf "$HOME/.config/$dir"
done

# 2. Restore Most Recent ~/.config-backup-<timestamp>
LATEST_BACKUP=$(ls -dt "$HOME"/.config-backup-* 2>/dev/null | head -n 1 || true)
if [ -n "$LATEST_BACKUP" ] && [ -d "$LATEST_BACKUP" ]; then
    echo -e "\033[1;36m[2/4] Restoring backup from $LATEST_BACKUP...\033[0m"
    cp -r "$LATEST_BACKUP/"* "$HOME/.config/" 2>/dev/null || true
else
    echo -e "\033[1;33m[2/4] No ~/.config-backup-* directory found to restore.\033[0m"
fi

# 3. Restore D-Bus Notification Daemon & Mint/Cinnamon Autostart Files
echo -e "\033[1;36m[3/4] Restoring D-Bus notification & autostart defaults...\033[0m"
systemctl --user disable --now swaync.service 2>/dev/null || true
systemctl --user unmask dunst.service 2>/dev/null || true
systemctl --user daemon-reload

rm -f "$HOME/.config/autostart/nemo-desktop.desktop" \
      "$HOME/.config/autostart/mintupdate.desktop" \
      "$HOME/.config/autostart/mintreport.desktop" \
      "$HOME/.config/autostart/cinnamon-screensaver.desktop"

# 4. Remove Login Session Entry (and optionally SwayFX binaries)
echo -e "\033[1;36m[4/4] Cleaning up login session entries...\033[0m"
sudo rm -f /usr/share/wayland-sessions/swayfx.desktop

if [ "$REMOVE_SWAYFX" = true ]; then
    echo -e "\033[1;33mRemoving compiled SwayFX & SceneFX binaries from /usr/local...\033[0m"
    sudo rm -f /usr/local/bin/sway /usr/local/bin/swaymsg /usr/local/bin/swaynag \
               /usr/local/lib/x86_64-linux-gnu/libscenefx* \
               /usr/local/lib/libscenefx*
    sudo rm -rf /usr/local/etc/sway /usr/local/include/scenefx /usr/local/share/wayland-sessions/sway.desktop
    sudo ldconfig
fi

echo -e "\033[1;32m======================================================\033[0m"
echo -e "\033[1;32m   ✔ Obsidian Sway DE uninstalled cleanly!            \033[0m"
echo -e "\033[1;32m======================================================\033[0m"
