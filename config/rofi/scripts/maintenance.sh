#!/usr/bin/env bash
export SUDO_ASKPASS="$HOME/.config/rofi/scripts/sudo.sh"

CHOICE=$(printf "    Update & Clean All\n  Deep Clean (Caches, Logs & Trash)" | \
  rofi -dmenu -i -p "Maintenance" -theme-str 'window {width: 420px;} listview {lines: 2;}')

case "$CHOICE" in
  *"Update & Clean All"*)
    kitty --class floating-maint -e bash -c '
      echo -e "\033[1;35m=== Obsidian System Maintenance ===\033[0m"
      if command -v apt >/dev/null; then
        sudo apt update && sudo apt upgrade -y && sudo apt autoremove -y && sudo apt autoclean
      elif command -v pacman >/dev/null; then
        if command -v yay >/dev/null; then yay -Syu --noconfirm; elif command -v paru >/dev/null; then paru -Syu --noconfirm; else sudo pacman -Syu --noconfirm; fi
      elif command -v dnf >/dev/null; then
        sudo dnf upgrade -y && sudo dnf autoremove -y
      fi
      command -v flatpak >/dev/null && flatpak update -y
      command -v pipx >/dev/null && pipx upgrade-all
      echo -e "\n\033[1;32m✔ All tasks complete! Press Enter to close...\033[0m"
      read -r
    '
    ;;
  *"Deep Clean"*)
    PASS=$(~/.config/rofi/scripts/sudo.sh)
    [ -z "$PASS" ] && exit 0
    if echo "$PASS" | sudo -S true 2>/dev/null; then
      echo "$PASS" | sudo -S journalctl --vacuum-time=7d >/dev/null 2>&1
      echo "$PASS" | sudo -S rm -rf /var/crash/* /tmp/* 2>/dev/null || true
      rm -rf ~/.cache/thumbnails/* ~/.local/share/Trash/files/* ~/.local/share/Trash/info/* 2>/dev/null || true
      command -v apt >/dev/null && echo "$PASS" | sudo -S apt clean
      notify-send "Obsidian Maintenance" "System & user caches purged."
    else
      notify-send -u critical "Obsidian Maintenance" "Authentication failed."
    fi
    ;;
esac
