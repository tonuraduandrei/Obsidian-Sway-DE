#!/usr/bin/env bash

rofi_menu() {
    rofi -dmenu -i -p "$1" -theme-str 'window {width: 460px;} listview {lines: 10;}'
}

rofi_pass() {
    rofi -dmenu -password -p "$1" \
        -theme-str 'window {width: 400px;} listview {enabled: false;} entry {placeholder: "Enter Wi-Fi password...";}'
}

STATE=$(nmcli -t -f WIFI general)
if [ "$STATE" = "disabled" ]; then
    CHOICE=$(printf "  Enable Wi-Fi" | rofi_menu "Wi-Fi (Disabled)")
    [ "$CHOICE" = "  Enable Wi-Fi" ] && nmcli radio wifi on && notify-send "Obsidian Wi-Fi" "Wi-Fi radio enabled"
    exit 0
fi

# Get active SSID and saved connections
ACTIVE_SSID=$(nmcli -t -f ACTIVE,SSID dev wifi | awk -F: '$1=="yes"{print $2; exit}')
SAVED_SSIDS=$(nmcli -t -f NAME,TYPE connection show | awk -F: '$2=="802-11-wireless"{print $1}')

# Build menu items
MENU="    Disable Wi-Fi\n  Rescan Networks\n  Forget Saved Network"
[ -n "$ACTIVE_SSID" ] && MENU+="\n    Disconnect ($ACTIVE_SSID)"

# List visible networks (deduplicated)
while IFS=: read -r in_use ssid sec signal; do
    [ -z "$ssid" ] && continue
    if [ "$in_use" = "*" ]; then
        MENU+="\n✔  ${ssid}  [${signal}%]"
    elif grep -Fxq "$ssid" <<< "$SAVED_SSIDS"; then
        MENU+="\n★  ${ssid}  [${signal}%] (Saved)"
    else
        LOCK=$([ -n "$sec" ] && [ "$sec" != "--" ] && echo "" || echo "")
        MENU+="\n${LOCK}  ${ssid}  [${signal}%]"
    fi
done < <(nmcli -t -f IN-USE,SSID,SECURITY,SIGNAL dev wifi list | awk -F: '!seen[$2]++')

CHOICE=$(printf "%b" "$MENU" | rofi_menu "Wi-Fi Networks")
[ -z "$CHOICE" ] && exit 0

case "$CHOICE" in
    *"Disable Wi-Fi"*)
        nmcli radio wifi off
        notify-send "Obsidian Wi-Fi" "Wi-Fi radio disabled"
        ;;
    *"Rescan Networks"*)
        notify-send "Obsidian Wi-Fi" "Scanning for networks..."
        nmcli dev wifi rescan 2>/dev/null
        exec "$0"
        ;;
    *"Disconnect"*)
        nmcli dev disconnect wlan0 2>/dev/null || nmcli connection down "$ACTIVE_SSID"
        notify-send "Obsidian Wi-Fi" "Disconnected from $ACTIVE_SSID"
        ;;
    *"Forget Saved Network"*)
        DEL=$(printf "%s\n" "$SAVED_SSIDS" | rofi_menu "Forget Network")
        [ -n "$DEL" ] && nmcli connection delete "$DEL" && notify-send "Obsidian Wi-Fi" "Forgot $DEL"
        ;;
    *)
        # Extract SSID between leading icon and trailing [XX%]
        SSID=$(echo "$CHOICE" | sed -E 's/^[^ ]+  //; s/  \[[0-9]+%\].*$//')
        if grep -Fxq "$SSID" <<< "$SAVED_SSIDS"; then
            notify-send "Obsidian Wi-Fi" "Connecting to $SSID..."
            nmcli connection up "$SSID" && notify-send "Obsidian Wi-Fi" "Connected to $SSID" || notify-send -u critical "Obsidian Wi-Fi" "Failed to connect to $SSID"
        else
            PASS=$(rofi_pass "Password for $SSID")
            [ -z "$PASS" ] && exit 0
            notify-send "Obsidian Wi-Fi" "Connecting to $SSID..."
            nmcli dev wifi connect "$SSID" password "$PASS" && notify-send "Obsidian Wi-Fi" "Connected to $SSID" || notify-send -u critical "Obsidian Wi-Fi" "Failed to connect to $SSID"
        fi
        ;;
esac
