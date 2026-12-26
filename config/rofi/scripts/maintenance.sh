#!/usr/bin/env bash
export SUDO_ASKPASS="$HOME/.config/rofi/scripts/sudo.sh"

CHOICE=$(printf "🚀  Update Packages\n🧹  Deep Clean (Caches, Logs & Trash)" | \
  rofi -dmenu -i -p "Maintenance" -theme-str 'window {width: 420px;} listview {lines: 2;}')

case "$CHOICE" in
  *"Update & Clean All"*)
    kitty --class floating-maint -e bash -c '
      echo -e "\033[1;35m=== Obsidian System Maintenance ===\033[0m"
      if command -v apt-get >/dev/null 2>&1; then
        sudo apt-get update && sudo apt-get upgrade -y && sudo apt-get autoremove -y && sudo apt-get autoclean
      elif command -v pacman >/dev/null 2>&1; then
        if command -v yay >/dev/null 2>&1; then
          yay -Syu --noconfirm
        elif command -v paru >/dev/null 2>&1; then
          paru -Syu --noconfirm
        else
          sudo pacman -Syu --noconfirm
        fi
      elif command -v dnf >/dev/null 2>&1; then
        sudo dnf upgrade --refresh -y && sudo dnf autoremove -y
      elif command -v zypper >/dev/null 2>&1; then
        sudo zypper refresh && sudo zypper update -y
      elif command -v xbps-install >/dev/null 2>&1; then
        sudo xbps-install -Suy && sudo xbps-remove -Oo
      elif command -v apk >/dev/null 2>&1; then
        sudo apk upgrade
      fi
      command -v flatpak >/dev/null 2>&1 && flatpak update -y
      command -v pipx >/dev/null 2>&1 && pipx upgrade-all
      echo -e "\n\033[1;32m✅ All tasks complete! Press Enter to close...\033[0m"
      read -r
    '
    ;;
  *"Deep Clean"*)
    PASS=$("$HOME/.config/rofi/scripts/sudo.sh")
    [ -z "$PASS" ] && exit 0
    if echo "$PASS" | sudo -S true 2>/dev/null; then
      BEFORE=$(df -k / | awk 'NR==2 {print $3}')

      command -v journalctl >/dev/null 2>&1 && echo "$PASS" | sudo -S journalctl --vacuum-time=7d >/dev/null 2>&1
      echo "$PASS" | sudo -S rm -rf /var/crash/* /tmp/* 2>/dev/null || true
      rm -rf "$HOME/.cache/thumbnails/"* "$HOME/.local/share/Trash/files/"* "$HOME/.local/share/Trash/info/"* 2>/dev/null || true

      # Clean bloated Chromium/Electron & app caches inside ~/.config
      find "$HOME/.config" -type d \( \
          -name "Cache" -o \
          -name "Code Cache" -o \
          -name "GPUCache" -o \
          -name "DawnCache" -o \
          -name "GrShaderCache" -o \
          -name "ShaderCache" -o \
          -name "CacheStorage" -o \
          -name "ScriptCache" \
      \) -exec rm -rf {} + 2>/dev/null || true

      # Clean crash reports inside ~/.config
      find "$HOME/.config" -type d -path "*/Crashpad/reports" -exec rm -rf {} + 2>/dev/null || true

      if command -v apt-get >/dev/null 2>&1; then
        echo "$PASS" | sudo -S apt-get clean
      elif command -v pacman >/dev/null 2>&1; then
        echo "$PASS" | sudo -S pacman -Sc --noconfirm
      elif command -v dnf >/dev/null 2>&1; then
        echo "$PASS" | sudo -S dnf clean all
      elif command -v zypper >/dev/null 2>&1; then
        echo "$PASS" | sudo -S zypper clean --all
      elif command -v xbps-remove >/dev/null 2>&1; then
        echo "$PASS" | sudo -S xbps-remove -O
      elif command -v apk >/dev/null 2>&1; then
        echo "$PASS" | sudo -S apk cache clean
      fi

      AFTER=$(df -k / | awk 'NR==2 {print $3}')
      FREED_MB=$(( (BEFORE - AFTER) / 1024 ))
      [ "$FREED_MB" -lt 0 ] && FREED_MB=0

      notify-send "Obsidian Maintenance" "System & user caches purged (${FREED_MB} MB freed)."
    else
      notify-send -u critical "Obsidian Maintenance" "Authentication failed."
    fi
    ;;
esac

