#!/usr/bin/env bash
if command -v gtklock >/dev/null; then
    gtklock -d -s "$HOME/.config/gtklock/style.css" \
        -m /usr/lib/x86_64-linux-gnu/gtklock/userinfo-module.so \
        -m /usr/lib/x86_64-linux-gnu/gtklock/playerctl-module.so \
        -m /usr/lib/x86_64-linux-gnu/gtklock/powerbar-module.so
else
    swaylock -f -c 080510
fi
