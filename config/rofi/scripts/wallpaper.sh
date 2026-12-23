#!/usr/bin/env bash
WALL_DIR="$HOME/Pictures"
RESTORE_SCRIPT="$HOME/.config/sway/scripts/restore-wallpaper.sh"
mkdir -p "$WALL_DIR" "$(dirname "$RESTORE_SCRIPT")"

# Build Rofi entries with thumbnail icons + an AMOLED Solid Black option
MENU_ITEMS="AMOLED Solid Black (#080510)\0icon\x1fpreferences-desktop-wallpaper\n"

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
    FULL_PATH="$WALL_DIR/$CHOICE"
    swaybg -i "$FULL_PATH" -m fill &
    cat << EOS > "$RESTORE_SCRIPT"
#!/usr/bin/env bash
pkill -x swaybg 2>/dev/null || true
swaybg -i "$FULL_PATH" -m fill &
EOS
    notify-send "Obsidian Wallpaper" "Applied $CHOICE"
fi

chmod +x "$RESTORE_SCRIPT"
