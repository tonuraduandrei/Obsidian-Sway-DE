#!/usr/bin/env bash
export PATH="$HOME/.local/bin:$PATH"

if command -v linecast >/dev/null 2>&1; then
    RAW=$(linecast weather --oneline 2>/dev/null | tr -d '\n')
    TOOLTIP=$(linecast weather --prose 2>/dev/null)
    if [ -n "$RAW" ]; then
        TEXT=$(python3 -c '
import re, sys
s = sys.argv[1].strip()
temp = re.search(r"[+-]?\d+\s*°[CF]?", s)
emoji = re.search(r"[^\w\s.,°%+-/\\|()\[\]:]", s)
icon = emoji.group(0) if emoji else "🌤️"
print(f"{icon} {temp.group(0)}" if temp else s)
' "$RAW")
        python3 -c 'import json, sys; print(json.dumps({"text": sys.argv[1], "tooltip": sys.argv[2]}))' "$TEXT" "${TOOLTIP:-Click to open Linecast}"
        exit 0
    fi
fi

# Fallback to wttr.in via curl (works on any distro out of the box)
TEXT=$(curl -sfG --max-time 6 "https://wttr.in" --data-urlencode "format=1" | tr -d '\n' | tr -s ' ' | sed 's/^ //;s/ $//')
TOOLTIP=$(curl -sfG --max-time 6 "https://wttr.in" --data-urlencode "format=%l: %C %t (Feels like %f) | Wind: %w | Humidity: %h" | tr -d '\n')

if [ -n "$TEXT" ]; then
    python3 -c 'import json, sys; print(json.dumps({"text": sys.argv[1], "tooltip": sys.argv[2]}))' "$TEXT" "${TOOLTIP:-Weather}"
else
    echo '{"text": "", "class": "empty"}'
fi
