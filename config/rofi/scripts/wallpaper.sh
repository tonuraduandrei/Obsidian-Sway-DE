#!/usr/bin/env bash
WALL_DIR="$HOME/Pictures"
DEFAULT_WALL="$HOME/.config/sway/obsidian-default.png"
RESTORE_SCRIPT="$HOME/.config/sway/scripts/restore-wallpaper.sh"
mkdir -p "$WALL_DIR" "$(dirname "$RESTORE_SCRIPT")"

MENU_ITEMS="AMOLED Solid Black (#080510)\0icon\x1fpreferences-desktop-wallpaper\n"
if [ -f "$DEFAULT_WALL" ]; then
    MENU_ITEMS+="Obsidian Default\0icon\x1f${DEFAULT_WALL}\n"
fi

while IFS= read -r -d '' img; do
    rel="${img#$WALL_DIR/}"
    MENU_ITEMS+="${rel}\0icon\x1f${img}\n"
done < <(find "$WALL_DIR" -maxdepth 3 -type f \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.webp" \) -print0 | sort -z)

CHOICE=$(printf "%b" "$MENU_ITEMS" | rofi -dmenu -i -p "Wallpaper" -show-icons \
    -theme-str 'window {width: 820px;} listview {columns: 3; lines: 3;} element {orientation: vertical; padding: 10px;} element-icon {size: 150px;} element-text {horizontal-align: 0.5;}')

[ -z "$CHOICE" ] && exit 0

pkill -x swaybg 2>/dev/null || true

if [[ "$CHOICE" == "AMOLED Solid Black"* ]]; then
    swaymsg "output * bg #080510 solid_color"
    cat << 'EOS' > "$RESTORE_SCRIPT"
#!/usr/bin/env bash
pkill -x swaybg 2>/dev/null || true
swaymsg "output * bg #080510 solid_color"
EOS
    notify-send "Obsidian Wallpaper" "Applied AMOLED Solid Black (#080510)"
else
    if [[ "$CHOICE" == "Obsidian Default" ]]; then
        FULL_PATH="$DEFAULT_WALL"
    else
        FULL_PATH="$WALL_DIR/$CHOICE"
    fi
    ESCAPED_PATH=$(printf '%q' "$FULL_PATH")
    swaybg -i "$FULL_PATH" -m fill >/dev/null 2>&1 &
    disown
    cat << EOS > "$RESTORE_SCRIPT"
#!/usr/bin/env bash
pkill -x swaybg 2>/dev/null || true
swaybg -i $ESCAPED_PATH -m fill >/dev/null 2>&1 &
disown
EOS
    notify-send "Obsidian Wallpaper" "Applied $CHOICE"
fi

chmod +x "$RESTORE_SCRIPT"
