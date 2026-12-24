#!/usr/bin/env bash

rofi_menu() {
    rofi -dmenu -i -p "$1" -theme-str 'window {width: 460px;} listview {lines: 10;}'
}

if ! command -v bluetoothctl >/dev/null; then
    notify-send -u critical "Obsidian Bluetooth" "bluez (bluetoothctl) is not installed"
    exit 1
fi

POWERED=$(timeout 2 bluetoothctl show 2>/dev/null | awk '/Powered:/{print $2}')
if [ "$POWERED" != "yes" ]; then
    CHOICE=$(printf "🦷  Enable Bluetooth" | rofi_menu "Bluetooth (Off)")
    if [ "$CHOICE" = "🦷  Enable Bluetooth" ]; then
        rfkill unblock bluetooth 2>/dev/null
        bluetoothctl power on && notify-send "Obsidian Bluetooth" "Bluetooth powered on"
    fi
    exit 0
fi

MENU="❌  Disable Bluetooth\n🔄  Scan for Devices (6s)\n🗑️  Forget / Unpair Device"

while read -r _ mac name; do
    [ -z "$mac" ] && continue
    INFO=$(timeout 2 bluetoothctl info "$mac" 2>/dev/null)
    CONN=$(echo "$INFO" | awk '/Connected:/{print $2}')
    PAIRED=$(echo "$INFO" | awk '/Paired:/{print $2}')
    BAT=$(echo "$INFO" | grep -oP 'Battery Percentage:.*\(\K\d+(?=\))')
    BAT_STR=$([ -n "$BAT" ] && echo " [${BAT}%]" || echo "")

    if [ "$CONN" = "yes" ]; then
        MENU+="\n✅  ${name}${BAT_STR}  (${mac})"
    elif [ "$PAIRED" = "yes" ]; then
        MENU+="\n⭐  ${name}  (${mac})"
    else
        MENU+="\n🔍  ${name}  (${mac})"
    fi
done < <(timeout 2 bluetoothctl devices 2>/dev/null)

CHOICE=$(printf "%b" "$MENU" | rofi_menu "Bluetooth Devices")
[ -z "$CHOICE" ] && exit 0

case "$CHOICE" in
    *"Disable Bluetooth"*)
        bluetoothctl power off
        notify-send "Obsidian Bluetooth" "Bluetooth powered off"
        ;;
    *"Scan for Devices"*)
        notify-send "Obsidian Bluetooth" "Scanning for 6 seconds..."
        timeout 6 bluetoothctl scan on >/dev/null 2>&1
        exec "$0"
        ;;
    *"Forget / Unpair Device"*)
        PAIRED_LIST=$(bluetoothctl devices Paired 2>/dev/null | sed 's/^Device //')
        [ -z "$PAIRED_LIST" ] && PAIRED_LIST=$(bluetoothctl paired-devices 2>/dev/null | sed 's/^Device //')
        [ -z "$PAIRED_LIST" ] && notify-send "Obsidian Bluetooth" "No paired devices" && exit 0
        TARGET=$(printf "%s\n" "$PAIRED_LIST" | rofi_menu "Unpair Device")
        if [ -n "$TARGET" ]; then
            MAC=$(echo "$TARGET" | awk '{print $1}')
            NAME=$(echo "$TARGET" | cut -d' ' -f2-)
            bluetoothctl remove "$MAC"
            notify-send "Obsidian Bluetooth" "Removed $NAME"
        fi
        ;;
    *)
        MAC=$(echo "$CHOICE" | grep -oP '\(\K([0-9A-F]{2}:){5}[0-9A-F]{2}(?=\))')
        NAME=$(echo "$CHOICE" | sed -E 's/^[^ ]+  //; s/  \[[0-9]+%\]//; s/  \(([0-9A-F]{2}:){5}[0-9A-F]{2}\)$//')
        [ -z "$MAC" ] && exit 0

        if [[ "$CHOICE" == ✅* ]]; then
            bluetoothctl disconnect "$MAC" && notify-send "Obsidian Bluetooth" "Disconnected $NAME"
        else
            notify-send "Obsidian Bluetooth" "Connecting to $NAME..."
            bluetoothctl trust "$MAC" >/dev/null 2>&1
            bluetoothctl connect "$MAC" && notify-send "Obsidian Bluetooth" "Connected to $NAME" || notify-send -u critical "Obsidian Bluetooth" "Failed to connect to $NAME"
        fi
        ;;
esac


