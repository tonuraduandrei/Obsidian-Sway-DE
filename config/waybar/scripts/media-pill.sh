#!/usr/bin/env bash

STATUS=$(playerctl status 2>/dev/null)
if [ -z "$STATUS" ]; then
    exit 0
fi

ICON="⏸️"
[ "$STATUS" = "Playing" ] && ICON="▶️"

TITLE=$(playerctl metadata title 2>/dev/null)
ARTIST=$(playerctl metadata artist 2>/dev/null)
ALBUM=$(playerctl metadata album 2>/dev/null)
PLAYER=$(playerctl metadata --format '{{ playerName }}' 2>/dev/null)

# Compact 35-character text for the bar pill
SHORT_TEXT=$(printf "%s %s" "$ICON" "$TITLE" | cut -c1-35)

# Full multi-line details for the hover tooltip
TOOLTIP="$ICON $TITLE"
[ -n "$ARTIST" ] && TOOLTIP="$TOOLTIP\n👤 $ARTIST"
[ -n "$ALBUM" ] && [ "$ALBUM" != "$TITLE" ] && TOOLTIP="$TOOLTIP\n💿 $ALBUM"
[ -n "$PLAYER" ] && TOOLTIP="$TOOLTIP\n🎵 ${PLAYER^} • $STATUS"

# Output valid JSON using Python so quotes/special characters in song titles never break Waybar
python3 -c 'import json, sys; print(json.dumps({"text": sys.argv[1], "tooltip": sys.argv[2].replace("\\n", "\n")}))' "$SHORT_TEXT" "$TOOLTIP"
