#!/usr/bin/env bash
pkill -x swaybg 2>/dev/null || true
swaybg -i "/home/radu/Pictures/obsidian-default.png" -m fill &
