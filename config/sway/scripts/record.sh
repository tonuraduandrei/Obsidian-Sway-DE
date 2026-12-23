#!/usr/bin/env bash
VID_DIR="$HOME/Videos"
mkdir -p "$VID_DIR"

if pgrep -x wf-recorder >/dev/null; then
    pkill -SIGINT wf-recorder
    notify-send "Obsidian Recorder" "Video saved to ~/Videos"
    exit 0
fi

OUT="$VID_DIR/rec-$(date +%Y%m%d-%H%M%S).mp4"
notify-send "Obsidian Recorder" "Recording started (Ctrl+Alt+Shift+R to stop)"

# Try Intel/AMD hardware VA-API first; fall back to CPU libx264 if unavailable
if [ -e /dev/dri/renderD128 ] && wf-recorder -d /dev/dri/renderD128 -c h264_vaapi -f "$OUT" 2>/dev/null; then
    exit 0
else
    wf-recorder -c libx264 -f "$OUT"
fi
