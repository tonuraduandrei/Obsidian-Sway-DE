#!/usr/bin/env bash
case "$1" in
    up)
        pactl set-sink-mute @DEFAULT_SINK@ 0
        pactl set-sink-volume @DEFAULT_SINK@ +5%
        ;;
    down)
        pactl set-sink-volume @DEFAULT_SINK@ -5%
        ;;
    mute)
        pactl set-sink-mute @DEFAULT_SINK@ toggle
        ;;
esac

MUTED=$(pactl get-sink-mute @DEFAULT_SINK@ | awk '{print $2}')
VOL=$(pactl get-sink-volume @DEFAULT_SINK@ | grep -oP '\d+(?=%)' | head -n 1)
[ -z "$VOL" ] && VOL=0

if [ "$MUTED" = "yes" ]; then
    notify-send -u low -t 1500 \
        -h string:x-canonical-private-synchronous:obsidian-volume \
        -h int:value:0 \
        "🔇 Volume: Muted" ""
else
    if [ "$VOL" -ge 65 ]; then
        ICON="🔊"
    elif [ "$VOL" -ge 25 ]; then
        ICON="🔉"
    else
        ICON="🔈"
    fi

    # Cap visual bar at 100 even if over-amplified
    BAR_VAL=$((VOL > 100 ? 100 : VOL))
    notify-send -u low -t 1500 \
        -h string:x-canonical-private-synchronous:obsidian-volume \
        -h int:value:"$BAR_VAL" \
        "${ICON} Volume: ${VOL}%" ""
fi
