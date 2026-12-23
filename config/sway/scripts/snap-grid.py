#!/usr/bin/env python3
import json
import subprocess
import sys

def sway_json(cmd):
    return json.loads(subprocess.check_output(["swaymsg", "-t", cmd], text=True))

def main():
    pos = sys.argv[1] if len(sys.argv) > 1 else "center"
    outputs = sway_json("get_outputs")
    out = next((o for o in outputs if o.get("focused")), outputs[0])
    r = out["rect"]
    gap = 12
    top = 48  # Clearance below Waybar

    usable_w = r["width"] - (gap * 2)
    usable_h = r["height"] - top - gap
    half_w = (usable_w - gap) // 2
    half_h = (usable_h - gap) // 2

    if pos == "left":
        x, y, w, h = r["x"] + gap, r["y"] + top, half_w, usable_h
    elif pos == "right":
        x, y, w, h = r["x"] + gap + half_w + gap, r["y"] + top, half_w, usable_h
    elif pos == "top":
        x, y, w, h = r["x"] + gap, r["y"] + top, usable_w, half_h
    elif pos == "bottom":
        x, y, w, h = r["x"] + gap, r["y"] + top + half_h + gap, usable_w, half_h
    else:  # center
        w, h = int(usable_w * 0.68), int(usable_h * 0.72)
        x = r["x"] + (r["width"] - w) // 2
        y = r["y"] + top + (usable_h - h) // 2

    subprocess.run(["swaymsg", f"floating enable, resize set {w} {h}, move position {x} {y}"])

if __name__ == "__main__":
    main()
