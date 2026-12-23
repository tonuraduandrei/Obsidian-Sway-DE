#!/usr/bin/env python3
import os
import re
import subprocess

CONFIG_PATH = os.path.expanduser("~/.config/sway/config")

KEY_LABELS = {
    "$mod": "Super",
    "Mod4": "Super",
    "Mod1": "Alt",
    "Return": "Enter",
    "slash": "?",
    "question": "?",
    "XF86AudioRaiseVolume": "Vol+",
    "XF86AudioLowerVolume": "Vol-",
    "XF86AudioMute": "Mute",
    "XF86AudioMicMute": "MicMute",
    "XF86MonBrightnessUp": "Bright+",
    "XF86MonBrightnessDown": "Bright-",
    "XF86AudioPlay": "Play/Pause",
    "XF86AudioNext": "Next Track",
    "XF86AudioPrev": "Prev Track",
}

# Hide internal hardware fallback duplicates from the visual menu
HIDDEN_KEYS = {
    "Mod1+XF86MonBrightnessUp",
    "Mod1+XF86KbdBrightnessUp",
    "Mod1+XF86AudioMute",
    "$mod+question",
}

EXACT_NAMES = {
    "kill": "Close Active Window",
    "fullscreen toggle": "Toggle Fullscreen",
    "floating toggle": "Toggle Window Floating",
    "focus mode_toggle": "Switch Focus (Tiled / Floating)",
    "split h": "Split Horizontal",
    "split v": "Split Vertical",
    "reload": "Reload SwayFX Configuration",
    "exit": "Exit SwayFX Session",
    "focus left": "Focus Window Left",
    "focus right": "Focus Window Right",
    "focus up": "Focus Window Up",
    "focus down": "Focus Window Down",
    "move left": "Move Window Left",
    "move right": "Move Window Right",
    "move up": "Move Window Up",
    "move down": "Move Window Down",
    "kitty": "Open Terminal (Kitty)",
    "$term": "Open Terminal (Kitty)",
    "rofi -show drun": "Open App Launcher (Rofi)",
    "$menu": "Open App Launcher (Rofi)",
    "nemo": "Open File Manager (Nemo)",
    "swaync-client -t -sw": "Toggle Control Center Sidebar",
    "playerctl play-pause": "Play / Pause Media",
    "playerctl next": "Next Media Track",
    "playerctl previous": "Previous Media Track",
}

PARTIAL_NAMES = [
    ("floating-btop", "Open System Monitor (btop)"),
    ("cliphist", "Open Clipboard History"),
    ("lock.sh", "Lock Screen (gtklock)"),
    ("lock-theme.sh", "Open Lockscreen Theme Explorer"),
    ("swaylock", "Lock Screen"),
    ("record.sh", "Toggle Screen Recording (VA-API / x264)"),
    ("screenshot.sh region", "Region Screenshot (Save + Clipboard)"),
    ("screenshot.sh full", "Fullscreen Screenshot (Save + Clipboard)"),
    ("wallpaper.sh", "Open Visual Wallpaper Switcher"),
    ("wifi.sh", "Open Wi-Fi Network Menu"),
    ("bluetooth.sh", "Open Bluetooth Device Menu"),
    ("powermenu.sh", "Open Power & Reboot Menu"),
    ("keybinds.py", "Open Keybindings Cheatsheet"),
    ("float-grid.py", "Toggle Floating & Center Window"),
    ("snap-grid.py left", "Snap Floating Window Left Half"),
    ("snap-grid.py right", "Snap Floating Window Right Half"),
    ("snap-grid.py top", "Snap Floating Window Top Half"),
    ("snap-grid.py bottom", "Snap Floating Window Bottom Half"),
    ("snap-grid.py center", "Center Floating Window"),
    ("volume.sh up", "Volume Up (+5%)"),
    ("volume.sh down", "Volume Down (-5%)"),
    ("volume.sh mute", "Mute / Unmute Audio"),
    ("set-sink-volume @DEFAULT_SINK@ +", "Volume Up (+5%)"),
    ("set-sink-volume @DEFAULT_SINK@ -", "Volume Down (-5%)"),
    ("set-sink-mute @DEFAULT_SINK@ toggle", "Mute / Unmute Audio"),
    ("set-source-mute @DEFAULT_SOURCE@ toggle", "Mute / Unmute Microphone"),
    ("brightness.sh up", "Screen Brightness Up (+5%)"),
    ("brightness.sh down", "Screen Brightness Down (-5%)"),
    ("brightnessctl set +", "Screen Brightness Up (+5%)"),
    ("brightnessctl set 5%-", "Screen Brightness Down (-5%)"),
]

def prettify_key(raw_key):
    parts = raw_key.split("+")
    return " + ".join(KEY_LABELS.get(p, p.capitalize() if len(p) == 1 else p) for p in parts)

def prettify_cmd(raw_cmd):
    clean = raw_cmd.replace("exec ", "", 1).strip()

    if clean in EXACT_NAMES:
        return EXACT_NAMES[clean]

    m_ws = re.match(r"^workspace number (\d+)$", clean)
    if m_ws:
        return f"Switch to Workspace {m_ws.group(1)}"

    m_mv = re.match(r"^move container to workspace number (\d+)$", clean)
    if m_mv:
        return f"Move Window to Workspace {m_mv.group(1)}"

    for pattern, friendly in PARTIAL_NAMES:
        if pattern in clean:
            return friendly

    return clean

def parse_bindings():
    entries = []
    seen = set()
    if not os.path.exists(CONFIG_PATH):
        return entries

    with open(CONFIG_PATH, "r", encoding="utf-8") as f:
        for line in f:
            line = line.split("#", 1)[0].strip()
            if not line.startswith("bindsym "):
                continue
            tokens = [t for t in line.split()[1:] if not t.startswith("--")]
            if len(tokens) < 2:
                continue
            raw_key = tokens[0]
            if raw_key in HIDDEN_KEYS:
                continue
            combo = prettify_key(raw_key)
            cmd = " ".join(tokens[1:])
            if (combo, cmd) in seen:
                continue
            seen.add((combo, cmd))
            entries.append((combo, prettify_cmd(cmd), cmd))
    return entries

def main():
    bindings = parse_bindings()
    if not bindings:
        return

    lines = [f"{combo:<26} │ {label}" for combo, label, _ in bindings]
    proc = subprocess.run(
        [
            "rofi", "-dmenu", "-i", "-p", "Keybinds (Enter to Run)",
            "-format", "i",
            "-theme-str", "window {width: 760px;} listview {lines: 14;}"
        ],
        input="\n".join(lines),
        text=True,
        capture_output=True
    )

    if proc.returncode == 0 and proc.stdout.strip().isdigit():
        idx = int(proc.stdout.strip())
        _, _, sway_cmd = bindings[idx]
        subprocess.run(["swaymsg", sway_cmd])

if __name__ == "__main__":
    main()
