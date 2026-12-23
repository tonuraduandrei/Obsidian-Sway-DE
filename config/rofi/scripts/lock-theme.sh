#!/usr/bin/env bash
THEME_DIR="$HOME/.config/gtklock/themes"
PREV_DIR="$HOME/.config/gtklock/previews"
ACTIVE_CSS="$HOME/.config/gtklock/style.css"
STATE_FILE="$HOME/.config/gtklock/.current_theme"

CURRENT=$(cat "$STATE_FILE" 2>/dev/null || echo "obsidian-glass")

THEMES=(
    "obsidian-glass|Frosted Neon Purple"
    "amoled-minimal|True #000000 OLED"
    "neon-terminal|Cyan Matrix Frame"
    "cyber-crimson|Neon Crimson Card"
)

MENU=""
for entry in "${THEMES[@]}"; do
    name="${entry%%|*}"
    desc="${entry##*|}"
    icon="$PREV_DIR/${name}.png"
    if [ "$name" = "$CURRENT" ]; then
        MENU+="✔ ${name} (${desc})\0icon\x1f${icon}\n"
    else
        MENU+="${name} (${desc})\0icon\x1f${icon}\n"
    fi
done

CHOICE=$(printf "%b" "$MENU" | rofi -dmenu -i -p "Lockscreen Theme" -show-icons \
    -theme-str '
        window { width: 820px; }
        listview { columns: 2; lines: 2; spacing: 14px; }
        element { orientation: vertical; padding: 12px; border-radius: 14px; }
        element-icon { size: 190px; }
        element-text { horizontal-align: 0.5; margin: 6px 0 0 0; }
    ')

[ -z "$CHOICE" ] && exit 0

SELECTED=$(echo "$CHOICE" | sed -E 's/^✔ //; s/ \(.*$//')
if [ -f "$THEME_DIR/${SELECTED}.css" ]; then
    cp "$THEME_DIR/${SELECTED}.css" "$ACTIVE_CSS"
    echo "$SELECTED" > "$STATE_FILE"

    # Ask if user wants to preview lock immediately
    ACTION=$(printf "⚡  Lock Now to Preview\n✔  Keep Applied" | \
        rofi -dmenu -i -p "Applied: $SELECTED" -theme-str 'window {width: 380px;} listview {lines: 2;}')
    if [[ "$ACTION" == *"Lock Now"* ]]; then
        exec "$HOME/.config/sway/scripts/lock.sh"
    fi
fi
