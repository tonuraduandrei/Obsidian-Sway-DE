#!/usr/bin/env bash
BAT="/sys/class/power_supply/BAT0"
[ ! -d "$BAT" ] && BAT="/sys/class/power_supply/BAT1"
[ ! -d "$BAT" ] && echo '{"text": "", "class": "empty"}' && exit 0

CAP=$(cat "$BAT/capacity" 2>/dev/null || echo 0)
STATUS=$(cat "$BAT/status" 2>/dev/null || echo "Unknown")
THRESH_FILE="$BAT/charge_control_end_threshold"
CAP_STR=""
[ -f "$THRESH_FILE" ] && CAP_STR=" ($(cat "$THRESH_FILE"))"

if [ "$STATUS" = "Charging" ]; then
    ICON="⚡"
elif [ "$CAP" -ge 85 ]; then
    ICON=""
elif [ "$CAP" -ge 60 ]; then
    ICON=""
elif [ "$CAP" -ge 35 ]; then
    ICON=""
elif [ "$CAP" -ge 15 ]; then
    ICON=""
else
    ICON=""
fi

CLASS="normal"
if [ "$STATUS" != "Charging" ]; then
    [ "$CAP" -le 15 ] && CLASS="critical" || { [ "$CAP" -le 25 ] && CLASS="warning"; }
fi

POWER_NOW=""
if [ -f "$BAT/power_now" ]; then
    W=$(awk '{printf "%.1fW", $1/1000000}' "$BAT/power_now")
    POWER_NOW=" | Draw: $W"
fi

printf '{"text": "%s %s%%%s", "tooltip": "Battery: %s%% (%s)%s\\nLeft-click: Control Center\\nRight-click: Toggle 80%%/100%% Cap", "class": "%s"}\n' \
    "$ICON" "$CAP" "$CAP_STR" "$CAP" "$STATUS" "$POWER_NOW" "$CLASS"
