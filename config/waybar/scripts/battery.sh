#!/usr/bin/env bash

BAT_DIR="/sys/class/power_supply/BAT0"
[ ! -d "$BAT_DIR" ] && BAT_DIR="/sys/class/power_supply/BAT1"

if [ ! -d "$BAT_DIR" ]; then
    echo '{"text": "🔌 AC", "tooltip": "No battery detected", "class": "ac"}'
    exit 0
fi

CAP=$(cat "$BAT_DIR/capacity" 2>/dev/null || echo 0)
STATUS=$(cat "$BAT_DIR/status" 2>/dev/null || echo "Unknown")
THRESH=$(cat "$BAT_DIR/charge_control_end_threshold" 2>/dev/null || echo "100")

# Pick icon matching your emoji Waybar style
if [ "$STATUS" = "Charging" ]; then
    ICON="⚡"
elif [ "$CAP" -le 20 ]; then
    ICON="🪫"
else
    ICON="🔋"
fi

# Only show the cap badge & tooltip line when set to 80%
if [ "$THRESH" -eq 80 ]; then
    TEXT="${ICON} ${CAP}% 🛡️"
    TOOLTIP="Battery: ${CAP}% (${STATUS})\nCharge Limit: 80% (Active)\nRight-click: Disable 80% cap"
    CLASS="conservation"
else
    TEXT="${ICON} ${CAP}%"
    TOOLTIP="Battery: ${CAP}% (${STATUS})\nRight-click: Enable 80% charge cap"
    CLASS=$([ "$CAP" -le 20 ] && echo "warning" || echo "normal")
fi

printf '{"text": "%s", "tooltip": "%s", "class": "%s"}\n' "$TEXT" "$TOOLTIP" "$CLASS"

