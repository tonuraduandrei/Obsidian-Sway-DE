#!/usr/bin/env bash
PIC_DIR="$HOME/Pictures"
mkdir -p "$PIC_DIR"
OUT="$PIC_DIR/screenshot-$(date +%Y%m%d-%H%M%S).png"

case "$1" in
    region)
        GEOM=$(slurp 2>/dev/null)
        [ -z "$GEOM" ] && exit 0
        grim -g "$GEOM" "$OUT" && wl-copy < "$OUT"
        notify-send "Obsidian Capture" "Region saved & copied to clipboard"
        ;;
    full|*)
        grim "$OUT" && wl-copy < "$OUT"
        notify-send "Obsidian Capture" "Fullscreen saved & copied to clipboard"
        ;;
esac
