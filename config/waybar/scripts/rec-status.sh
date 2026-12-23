#!/usr/bin/env bash
PID=$(pgrep -x wf-recorder | head -n 1)
if [ -n "$PID" ]; then
    ELAPSED=$(ps -o etimes= -p "$PID" | tr -d ' ')
    MINS=$((ELAPSED / 60))
    SECS=$((ELAPSED % 60))
    printf '{"text": "● REC %02d:%02d", "tooltip": "Recording active (Left-click: Stop | Right-click: Open ~/Videos)", "class": "recording"}\n' "$MINS" "$SECS"
else
    echo '{"text": "", "class": "idle"}'
fi
