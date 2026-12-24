#!/usr/bin/env bash
pkill -x swaybg 2>/dev/null || true
swaybg -i "$HOME/.config/sway/obsidian-default.png" -m fill >/dev/null 2>&1 &
disown
