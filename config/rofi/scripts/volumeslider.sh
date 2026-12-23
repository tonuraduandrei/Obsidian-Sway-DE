#!/usr/bin/env bash

CUR_VOL=$(pactl get-sink-volume @DEFAULT_SINK@ | grep -Po '[0-9]+(?=%)' | head -n 1)
CUR_VOL=$((CUR_VOL > 100 ? 100 : CUR_VOL))
ACTIVE_IDX=$(( (CUR_VOL + 2) / 5 ))

ITEMS=""
for i in $(seq 0 20); do
    if [ "$i" -le "$ACTIVE_IDX" ] && [ "$CUR_VOL" -gt 0 ]; then
        ITEMS+="#\n"
    else
        ITEMS+="-\n"
    fi
done

IDX=$(printf "%b" "$ITEMS" | rofi -dmenu -format 'i' -selected-row "$ACTIVE_IDX" \
    -p "VOL ${CUR_VOL}%" \
    -theme-str '
        * { background-color: #1a1625; text-color: #e0d7ff; font: "Monospace 11"; }
        window { width: 420px; border: 1px; border-color: #9D4EDD; padding: 6px; location: northeast; anchor: northeast; x-offset: -10px; y-offset: 560px; }
        mainbox { children: [ inputbar, listview ]; }
        inputbar { children: [ prompt ]; margin: 0 0 4px 0; }
        prompt { text-color: #9D4EDD; }
        listview { columns: 21; lines: 1; spacing: 0px; fixed-columns: true; scrollbar: false; }
        element { padding: 4px 0px; }
        element selected { background-color: #9D4EDD; text-color: #ffffff; }
        element-text { horizontal-align: 0.5; background-color: inherit; text-color: inherit; }
    ')

if [[ "$IDX" =~ ^[0-9]+$ ]]; then
    NEW_VOL=$((IDX * 5))
    pactl set-sink-mute @DEFAULT_SINK@ 0
    pactl set-sink-volume @DEFAULT_SINK@ "${NEW_VOL}%"
    pkill -RTMIN+10 i3blocks
fi

