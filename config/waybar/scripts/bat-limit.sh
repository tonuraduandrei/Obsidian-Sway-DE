#!/usr/bin/env bash
THRESH="/sys/class/power_supply/BAT0/charge_control_end_threshold"
[ ! -f "$THRESH" ] && THRESH="/sys/class/power_supply/BAT1/charge_control_end_threshold"
STATE_FILE="/etc/obsidian-battery-limit"

if [ -f "$THRESH" ]; then
    CUR=$(cat "$THRESH")
    NEW=$([ "$CUR" -eq 80 ] && echo 100 || echo 80)

    if [ -w "$THRESH" ]; then
        echo "$NEW" > "$THRESH"
        [ -w "$STATE_FILE" ] && echo "$NEW" > "$STATE_FILE"
        notify-send "Obsidian Battery" "Charge limit set to ${NEW}%"
    else
        echo "$NEW" | pkexec tee "$THRESH" "$STATE_FILE" >/dev/null && \
            notify-send "Obsidian Battery" "Charge limit set to ${NEW}%"
    fi
else
    notify-send "Obsidian Battery" "Battery threshold control not exposed by kernel"
fi

