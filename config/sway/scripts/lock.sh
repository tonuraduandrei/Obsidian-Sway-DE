#!/usr/bin/env bash

if command -v gtklock >/dev/null 2>&1; then
    pgrep -x gtklock >/dev/null 2>&1 && exit 0

    MODULE_ARGS=()
    MODULE_DIRS=(
        /usr/lib/x86_64-linux-gnu/gtklock
        /usr/lib/aarch64-linux-gnu/gtklock
        /usr/lib64/gtklock
        /usr/lib/gtklock
        /usr/local/lib/x86_64-linux-gnu/gtklock
        /usr/local/lib/aarch64-linux-gnu/gtklock
        /usr/local/lib64/gtklock
        /usr/local/lib/gtklock
    )

    for mod in userinfo-module.so playerctl-module.so powerbar-module.so; do
        for dir in "${MODULE_DIRS[@]}"; do
            if [ -f "$dir/$mod" ]; then
                MODULE_ARGS+=(-m "$dir/$mod")
                break
            fi
        done
    done

    exec gtklock -d -s "$HOME/.config/gtklock/style.css" "${MODULE_ARGS[@]}"
else
    pgrep -x swaylock >/dev/null 2>&1 && exit 0
    exec swaylock -f -c 080510
fi
