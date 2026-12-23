#!/usr/bin/env bash
THRESH="/sys/class/power_supply/BAT0/charge_control_end_threshold"
[ ! -f "$THRESH" ] && THRESH="/sys/class/power_supply/BAT1/charge_control_end_threshold"
if [ -f "$THRESH" ]; then
    CUR=$(cat "$THRESH")
    NEW=$([ "$CUR" -eq 80 ] && echo 100 || echo 80)
    echo "$NEW" | pkexec tee "$THRESH" >/dev/null && notify-send "Obsidian Battery" "Charge limit set to ${NEW}%"
else
    notify-send "Obsidian Battery" "Battery threshold control not exposed by kernel"
fi
