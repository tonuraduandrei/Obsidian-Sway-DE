#!/usr/bin/env bash
if [ -f /var/run/reboot-required ]; then
    echo '{"text": "🔄 (!)", "tooltip": "System reboot required after updates", "class": "reboot-required"}'
else
    echo '{"text": "⚡", "tooltip": "Power Menu", "class": "normal"}'
fi

