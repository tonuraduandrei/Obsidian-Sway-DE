#!/usr/bin/env bash

rofi_menu() {
    rofi -dmenu -i -p "$1" -theme-str 'window {width: 460px;} listview {lines: 10;}'
}

rofi_pass() {
    rofi -dmenu -password -p "$1" \
        -theme-str 'window {width: 400px;} listview {enabled: false;} entry {placeholder: "Enter Wi-Fi password...";}'
}

# Build Wired menu options from all saved Ethernet & PPPoE profiles (e.g., RDS, fii internet)
ETH_MENU=""
ETH_DEVICES=$(nmcli -t -f DEVICE,TYPE,STATE device | awk -F: '$2=="ethernet" && $3!="unavailable"{print $1}')

if [ -n "$ETH_DEVICES" ]; then
    ACTIVE_WIRED=$(nmcli -t -f NAME,TYPE connection show --active | awk -F: '$2=="802-3-ethernet" || $2=="pppoe"{print $1}')
    ALL_WIRED=$(nmcli -t -f NAME,TYPE connection show | awk -F: '$2=="802-3-ethernet" || $2=="pppoe"{print $1}')

    if [ -n "$ALL_WIRED" ]; then
        while IFS= read -r conn; do
            [ -z "$conn" ] && continue
            if grep -Fxq "$conn" <<< "$ACTIVE_WIRED"; then
                ETH_MENU+="\n🔌  Disconnect Wired: ${conn}"
            else
                ETH_MENU+="\n🌐  Connect Wired: ${conn}"
            fi
        done <<< "$ALL_WIRED"
    else
        ETH_MENU="\n🌐  Wired (No Saved Profiles)"
    fi
else
    ETH_MENU="\n🚫  Wired (Cable Unplugged)"
fi

handle_wired_choice() {
    local choice="$1"
    local target="${choice#*: }"
    case "$choice" in
        *"Connect Wired:"*)
            notify-send "Obsidian Network" "Connecting to $target..."
            if nmcli connection up "$target"; then
                nmcli radio wifi off
                notify-send "Obsidian Network" "Connected to $target (Wi-Fi disabled)"
            else
                notify-send -u critical "Obsidian Network" "Failed to connect to $target"
            fi
            ;;
        *"Disconnect Wired:"*)
            if nmcli connection down "$target"; then
                nmcli radio wifi on
                notify-send "Obsidian Network" "Disconnected $target (Wi-Fi enabled)"
            fi
            ;;
    esac
}

STATE=$(nmcli -t -f WIFI general)
if [ "$STATE" = "disabled" ]; then
    MENU="📶  Enable Wi-Fi${ETH_MENU}"
    
    CHOICE=$(printf "%b" "$MENU" | rofi_menu "Network (Wi-Fi Disabled)")
    case "$CHOICE" in
        *"Enable Wi-Fi"*)
            nmcli radio wifi on && notify-send "Obsidian Network" "Wi-Fi radio enabled"
            ;;
        *"Connect Wired:"*|*"Disconnect Wired:"*)
            handle_wired_choice "$CHOICE"
            ;;
    esac
    exit 0
fi

# Get active SSID and saved connections
ACTIVE_SSID=$(nmcli -t -f ACTIVE,SSID dev wifi | awk -F: '$1=="yes"{print $2; exit}')
SAVED_SSIDS=$(nmcli -t -f NAME,TYPE connection show | awk -F: '$2=="802-11-wireless"{print $1}')

# Build menu items
MENU="📴  Disable Wi-Fi\n🔄  Rescan Networks\n🗑️  Forget Saved Network${ETH_MENU}"
[ -n "$ACTIVE_SSID" ] && MENU+="\n🔌  Disconnect Wi-Fi ($ACTIVE_SSID)"

# List visible networks (deduplicated)
while IFS=: read -r in_use ssid sec signal; do
    [ -z "$ssid" ] && continue
    if [ "$in_use" = "*" ]; then
        MENU+="\n✅  ${ssid}  [${signal}%]"
    elif grep -Fxq "$ssid" <<< "$SAVED_SSIDS"; then
        MENU+="\n⭐  ${ssid}  [${signal}%] (Saved)"
    else
        LOCK=$([ -n "$sec" ] && [ "$sec" != "--" ] && echo "🔒" || echo "🔓")
        MENU+="\n${LOCK}  ${ssid}  [${signal}%]"
    fi
done < <(nmcli -t -f IN-USE,SSID,SECURITY,SIGNAL dev wifi list | awk -F: '!seen[$2]++')

CHOICE=$(printf "%b" "$MENU" | rofi_menu "Network")
[ -z "$CHOICE" ] && exit 0

case "$CHOICE" in
    *"Disable Wi-Fi"*)
        nmcli radio wifi off
        notify-send "Obsidian Network" "Wi-Fi radio disabled"
        ;;
    *"Connect Wired:"*|*"Disconnect Wired:"*)
        handle_wired_choice "$CHOICE"
        ;;
    *"Rescan Networks"*)
        notify-send "Obsidian Network" "Scanning for networks..."
        nmcli dev wifi rescan 2>/dev/null
        exec "$0"
        ;;
    *"Disconnect Wi-Fi"*)
        WIFI_DEV=$(nmcli -t -f DEVICE,TYPE device | awk -F: '$2=="wifi"{print $1; exit}')
        nmcli dev disconnect "$WIFI_DEV" 2>/dev/null || nmcli connection down "$ACTIVE_SSID"
        notify-send "Obsidian Network" "Disconnected from $ACTIVE_SSID"
        ;;
    *"Forget Saved Network"*)
        DEL=$(printf "%s\n" "$SAVED_SSIDS" | rofi_menu "Forget Network")
        [ -n "$DEL" ] && nmcli connection delete "$DEL" && notify-send "Obsidian Network" "Forgot $DEL"
        ;;
    *)
        # Extract SSID between leading icon and trailing [XX%]
        SSID=$(echo "$CHOICE" | sed -E 's/^[^ ]+  //; s/  \[[0-9]+%\].*$//')
        if grep -Fxq "$SSID" <<< "$SAVED_SSIDS"; then
            notify-send "Obsidian Network" "Connecting to $SSID..."
            nmcli connection up "$SSID" && notify-send "Obsidian Network" "Connected to $SSID" || notify-send -u critical "Obsidian Network" "Failed to connect to $SSID"
        else
            PASS=$(rofi_pass "Password for $SSID")
            [ -z "$PASS" ] && exit 0
            notify-send "Obsidian Network" "Connecting to $SSID..."
            nmcli dev wifi connect "$SSID" password "$PASS" && notify-send "Obsidian Network" "Connected to $SSID" || notify-send -u critical "Obsidian Network" "Failed to connect to $SSID"
        fi
        ;;
esac

