#!/usr/bin/env python3
import os
import sys
import subprocess
import gi

gi.require_version("Gtk", "3.0")
try:
    gi.require_version("WebKit2", "4.1")
except ValueError:
    gi.require_version("WebKit2", "4.0")
from gi.repository import Gtk, WebKit2

AUTOSTART_FLAG = os.path.expanduser("~/.config/welcome/.show_on_startup")

HTML_CONTENT = """<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<style>
  :root {
    --bg: #080510;
    --card: #120B24;
    --border: #9D4EDD;
    --accent: #C77DFF;
    --text: #E0AAFF;
    --muted: #8E7AA8;
  }
  * { box-sizing: border-box; font-family: 'JetBrains Mono', sans-serif; }
  body {
    margin: 0; padding: 24px; background: var(--bg); color: var(--text);
    display: flex; flex-direction: column; height: 100vh; justify-content: space-between;
  }
  header { border-bottom: 1px solid rgba(157,78,221,0.4); padding-bottom: 12px; }
  h1 { margin: 0; font-size: 22px; color: var(--accent); letter-spacing: 0.5px; }
  p.sub { margin: 6px 0 0; font-size: 12.5px; color: var(--muted); }
  .grid {
    display: grid; grid-template-columns: repeat(3, 1fr); gap: 12px; margin: 18px 0;
  }
  .card {
    background: var(--card); border: 1px solid rgba(157,78,221,0.45);
    border-radius: 12px; padding: 14px; cursor: pointer; transition: all 0.18s ease;
  }
  .card:hover {
    border-color: var(--accent); background: #1B1036; transform: translateY(-2px);
  }
  .card h3 { margin: 0 0 6px; font-size: 13.5px; color: var(--accent); }
  .card span { font-size: 11.5px; color: var(--muted); display: block; line-height: 1.35; }
  footer {
    display: flex; justify-content: space-between; align-items: center;
    border-top: 1px solid rgba(157,78,221,0.35); padding-top: 12px; font-size: 12px;
  }
  label { display: flex; align-items: center; gap: 8px; cursor: pointer; color: var(--text); }
  input[type="checkbox"] { accent-color: var(--border); width: 15px; height: 15px; }
  button.close-btn {
    background: var(--border); color: var(--bg); border: none; border-radius: 8px;
    padding: 7px 16px; font-weight: 800; cursor: pointer;
  }
  button.close-btn:hover { background: var(--accent); }
</style>
</head>
<body>
  <header>
    <h1>◈ Welcome to Obsidian Sway DE</h1>
    <p class="sub">AMOLED Black & Neon Purple Wayland Environment powered by SwayFX 0.6</p>
  </header>

  <div class="grid">
    <div class="card" onclick="runAction('keybinds')">
      <h3>⌨ Keybindings (Super + ?)</h3>
      <span>Search every SwayFX shortcut & press Enter to run live.</span>
    </div>
    <div class="card" onclick="runAction('control_center')">
      <h3>⚙ Control Center (Super + N)</h3>
      <span>Slide-out Wi-Fi, Bluetooth, brightness, volume & media panel.</span>
    </div>
    <div class="card" onclick="runAction('wallpapers')">
      <h3>🖼 Wallpapers (Super + W)</h3>
      <span>Visual thumbnail grid switcher or AMOLED solid black.</span>
    </div>
    <div class="card" onclick="runAction('displays')">
      <h3>🖥 Displays (nwg-displays)</h3>
      <span>Configure monitor resolution, refresh rate & scaling.</span>
    </div>
    <div class="card" onclick="runAction('appearance')">
      <h3>🎨 Appearance (GTK Theme)</h3>
      <span>Customize Adwaita-AMOLED, icons & cursor themes.</span>
    </div>
    <div class="card" onclick="runAction('record')">
      <h3>⏺ VA-API Screen Record</h3>
      <span>Toggle hardware capture via Ctrl + Alt + Shift + R.</span>
    </div>
  </div>

  <footer>
    <label>
      <input type="checkbox" id="startupChk" __CHECKED__ onchange="toggleStartup(this.checked)">
      Show this welcome screen on startup
    </label>
    <button class="close-btn" onclick="runAction('close')">Get Started</button>
  </footer>

  <script>
    function runAction(name) {
      window.webkit.messageHandlers.obsidian.postMessage("action:" + name);
    }
    function toggleStartup(val) {
      window.webkit.messageHandlers.obsidian.postMessage("startup:" + (val ? "1" : "0"));
    }
  </script>
</body>
</html>
"""

COMMANDS = {
    "keybinds": ["python3", os.path.expanduser("~/.config/rofi/scripts/keybinds.py")],
    "control_center": ["swaync-client", "-t", "-sw"],
    "wallpapers": ["bash", os.path.expanduser("~/.config/rofi/scripts/wallpaper.sh")],
    "displays": ["nwg-displays"],
    "appearance": ["lxappearance"],
    "record": ["bash", os.path.expanduser("~/.config/sway/scripts/record.sh")],
}

class WelcomeWindow(Gtk.Window):
    def __init__(self):
        super().__init__(title="Obsidian Sway DE — Welcome")
        self.set_default_size(760, 440)
        self.set_resizable(False)
        self.set_position(Gtk.WindowPosition.CENTER)

        manager = WebKit2.UserContentManager()
        manager.register_script_message_handler("obsidian")
        manager.connect("script-message-received::obsidian", self.on_message)

        webview = WebKit2.WebView.new_with_user_content_manager(manager)
        checked = "checked" if os.path.exists(AUTOSTART_FLAG) else ""
        webview.load_html(HTML_CONTENT.replace("__CHECKED__", checked), "file:///")

        self.add(webview)
        self.connect("destroy", Gtk.main_quit)

    def on_message(self, _manager, result):
        msg = result.get_js_value().to_string()
        if msg.startswith("startup:"):
            if msg.endswith("1"):
                open(AUTOSTART_FLAG, "w").close()
            elif os.path.exists(AUTOSTART_FLAG):
                os.remove(AUTOSTART_FLAG)
        elif msg.startswith("action:"):
            act = msg.split(":", 1)[1]
            if act == "close":
                Gtk.main_quit()
            elif act in COMMANDS:
                subprocess.Popen(COMMANDS[act])

if __name__ == "__main__":
    if "--autostart" in sys.argv and not os.path.exists(AUTOSTART_FLAG):
        sys.exit(0)
    win = WelcomeWindow()
    win.show_all()
    Gtk.main()
