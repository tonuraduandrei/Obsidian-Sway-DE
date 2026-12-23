#!/usr/bin/env bash
DATA=$(curl -sf --max-time 4 "https://wttr.in" | tr -s ' ')
if [ -n "$DATA" ]; then
    echo "{\"text\": \"$DATA\", \"tooltip\": \"Weather (Click to refresh)\"}"
else
    echo '{"text": "", "class": "empty"}'
fi
