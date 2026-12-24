# Obsidian Sway DE

A Wayland successor to [obsidian-i3-de](https://github.com/tonuraduandrei/obsidian-i3-de), delivering an **AMOLED black** and **neon purple** desktop setup built on **Sway**, **Waybar**, **Rofi**, and **gtklock**.

## Screenshots

| Desktop Overview | Rofi Launcher |
| :---: | :---: |
| ![Desktop Overview](screenshots/desktop.png) | ![Rofi Launcher](screenshots/rofi.png) |

## Highlights

* **Wayland Compositor (Sway):** Includes custom window tiling helpers (`float-grid.py`, `snap-grid.py`), screen recording (`record.sh`), and screenshot scripts (`screenshot.sh`).
* **Custom Waybar Modules:** Live status indicators for battery charge limits (`bat-limit.sh`), power profiles (`power-status.sh`), recording status (`rec-status.sh`), and weather (`weather.sh`).
* **Interactive Rofi Menus:** Built-in menus for Wi-Fi (`wifi.sh`), Bluetooth (`bluetooth.sh`), Power (`powermenu.sh`), Volume (`volumeslider.sh`), Wallpaper switching (`wallpaper.sh`), Maintenance (`maintenance.sh`), and a searchable Keybind Cheatsheet (`keybinds.py`).
* **Themed Lockscreen (`gtklock`):** Four switchable CSS themes (`amoled-minimal`, `cyber-crimson`, `neon-terminal`, `obsidian-glass`) with live visual previews.
* **First-Boot Welcome Hub:** Python-based onboarding screen (`welcome.py`) and matching `swaync` notifications, `kitty` terminal, and `Adwaita-AMOLED` GTK theme.
  > **Note:** The Waybar weather module works out of the box via `wttr.in` (`curl`), or you can optionally install [`linecast`]([https://github.com](https://github.com/ashuttl/linecast)) via `pipx` (`pipx install linecast && linecast icons emoji`) for richer weather icons, tooltips, and an interactive forecast dashboard on click.
* **System Monitor Shortcut (`Ctrl+Shift+Escape`):** Automatically launches `btm` (bottom) if installed, or seamlessly falls back to `btop` out of the box.

## Installation

1. Check [DEPENDENCIES.md](DEPENDENCIES.md) for required Wayland packages.
2. Clone and run the installer:
   ```bash
   git clone https://github.com/tonuraduandrei/Obsidian-Sway-DE.git
   cd Obsidian-Sway-DE
   chmod +x install.sh
   ./install.sh
   ```
3. To revert changes, run `./uninstall.sh`.

## License

Licensed under the [MIT License](LICENSE).
