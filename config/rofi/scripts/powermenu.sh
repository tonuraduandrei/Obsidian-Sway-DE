#!/usr/bin/env bash
REBOOT_LABEL="🔄  Reboot"
[ -f /var/run/reboot-required ] && REBOOT_LABEL="🔄  Reboot [UPDATE REQUIRED]"

CHOICE=$(printf "🔒  Lock Screen\n💤  Suspend\n🚪  Logout\n%s\n🔌  Shutdown" "$REBOOT_LABEL" | \
    rofi -dmenu -i -p "Power" -theme-str 'window {width: 340px;} listview {lines: 5;}')

case "$CHOICE" in
    *"Lock"*)     $HOME/.config/sway/scripts/lock.sh ;;
    *"Suspend"*)  systemctl suspend ;;
    *"Logout"*)   swaymsg exit ;;
    *"Reboot"*)   systemctl reboot ;;
    *"Shutdown"*) systemctl poweroff ;;
esac


