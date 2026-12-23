#!/usr/bin/env python3
import json
import subprocess

def sway_json(cmd):
    out = subprocess.check_output(["swaymsg", "-t", cmd], text=True)
    return json.loads(out)

def find_focused(node):
    if node.get("focused"):
        return node
    for child in node.get("nodes", []) + node.get("floating_nodes", []):
        res = find_focused(child)
        if res:
            return res
    return None

def main():
    tree = sway_json("get_tree")
    win = find_focused(tree)
    if not win:
        return

    outputs = sway_json("get_outputs")
    active_out = next((o for o in outputs if o.get("focused")), outputs[0])
    rect = active_out["rect"]
    sw, sh = rect["width"], rect["height"]
    gap = 16
    bar_h = 46

    is_floating = win.get("type") == "floating_con"

    # Toggle to floating and center nicely at 65% screen size
    if not is_floating:
        fw, fh = int(sw * 0.65), int(sh * 0.65)
        fx = rect["x"] + (sw - fw) // 2
        fy = rect["y"] + bar_h + (sh - bar_h - fh) // 2
        subprocess.run(["swaymsg", f"floating enable, resize set {fw} {fh}, move position {fx} {fy}"])
    else:
        # Already floating -> return to tiled grid
        subprocess.run(["swaymsg", "floating disable"])

if __name__ == "__main__":
    main()
