# 🖤 Obsidian Sway DE

A sleek, AMOLED-dark desktop environment configuration built around **Sway**, **Waybar**, **Rofi**, and **Kitty**.

![Desktop Preview](screenshots/desktop.png)

## ✨ Features

* **AMOLED Dark Aesthetic:** Deep black (`#000000`) surfaces paired with custom GTK (`Adwaita-AMOLED`) and `gtklock` themes (`amoled-minimal`, `cyber-crimson`, `neon-terminal`, `obsidian-glass`).
* **Custom Rofi Menus:** Interactive scripts for Wi-Fi, Bluetooth, Power Menu, Volume Slider, Wallpaper Switcher, Lock Theme Selector, Maintenance, and a Keybind Cheatsheet.
* **Smart Waybar Modules:** Custom scripts for battery status, charging thresholds (`bat-limit.sh`), power profiles, screen recording indicators, and weather.
* **Window Management Helpers:** Floating and snapping grid scripts (`float-grid.py`, `snap-grid.py`) for Sway.
* **First-Boot Welcome App:** Python-based welcome screen (`welcome.py`) to help navigate shortcuts and settings.

![Rofi Menu Preview](screenshots/rofi.png)

## 🛠️ Included Components

| Component | Purpose | Location |
| :--- | :--- | :--- |
| **Sway** | Wayland compositor & window manager | `config/sway/` |
| **Waybar** | Status bar & custom system modules | `config/waybar/` |
| **Rofi** | Application launcher & system menus | `config/rofi/` |
| **Kitty** | GPU-accelerated terminal emulator | `config/kitty/` |
| **gtklock / swaylock** | Lockscreen with switchable CSS themes | `config/gtklock/` |
| **swaync** | Notification daemon | `config/swaync/` |

## 🚀 Installation

1. **Review dependencies:** Check [DEPENDENCIES.md](DEPENDENCIES.md) to ensure all required packages are installed on your system.
2. **Clone the repository:**
   ```bash
   git clone https://github.com
   cd Obsidian-Sway-DE
   ```
3. **Run the installer:**
   ```bash
   chmod +x install.sh
   ./install.sh
   ```

To revert the changes and remove the configuration files, run `./uninstall.sh`.

## 📄 License

This project is licensed under the MIT License — see the [LICENSE](LICENSE) file for details.
