#!/usr/bin/env bash
case "$1" in
    up)   brightnessctl -q set +5% ;;
    down) brightnessctl -q set 5%- ;;
esac

CUR=$(brightnessctl get)
MAX=$(brightnessctl max)
PCT=$((CUR * 100 / MAX))

notify-send -u low -t 1500 \
    -h string:x-canonical-private-synchronous:obsidian-brightness \
    -h int:value:"$PCT" \
    "☀ Brightness: ${PCT}%" ""
