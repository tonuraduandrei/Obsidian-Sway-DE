# Obsidian Sway DE

A Wayland successor to [obsidian-i3-de](https://github.com/tonuraduandrei/obsidian-i3-de), delivering an **AMOLED black (`#080510`)** and **neon purple (`#9D4EDD` / `#C77DFF`)** desktop environment built on **SwayFX**, **Waybar**, **Rofi**, and **swaync**.

## Screenshots

![Desktop Overview](screenshots/desktop.png)
![Rofi Launcher](screenshots/rofi.png)

## Supported Distributions

* **Debian / Ubuntu / Mint (`apt`):** Installs Wayland dependencies automatically and compiles SwayFX 0.6.2 + SceneFX 0.5 from source.
* **Arch / EndeavourOS / CachyOS (`pacman`):** Installs official packages and pulls `swayfx` via `yay` or `paru`.
* **Fedora / Nobara (`dnf`):** Installs dependencies and enables the `swayfx/swayfx` Copr repository.
* **openSUSE (`zypper`), Void (`xbps`), & Alpine (`apk`):** Installs native Wayland utilities and builds SwayFX from source.
* **Manual Setup:** See [DEPENDENCIES.md](DEPENDENCIES.md) for package names on other Linux distributions.

## Core Components & Features

* **Compositor & Tiling (`SwayFX`):** Rounded corners, blur, shadows, custom grid-snapping scripts (`float-grid.py`, `snap-grid.py`), screen capture (`record.sh`), and region screenshots (`screenshot.sh`).
* **Top Bar (`Waybar`):** Interactive modules for battery thresholds (`bat-limit.sh`), power profiles (`power-status.sh`), recording status (`rec-status.sh`), and live weather (`weather.sh`).
* **Interactive Menus (`Rofi`):** Unified menus for Wi-Fi (`wifi.sh`), Bluetooth (`bluetooth.sh`), Power (`powermenu.sh`), Audio (`volumeslider.sh`), Wallpapers (`wallpaper.sh`), System Maintenance (`maintenance.sh`), and a searchable Keybind Cheatsheet (`keybinds.py`).
* **Lockscreen (`swaylock` / optional `gtklock`):** Uses `swaylock` by default, or installs `gtklock` with four custom CSS themes (`amoled-minimal`, `cyber-crimson`, `neon-terminal`, `obsidian-glass`) when passed `--with-gtklock`.
* **Onboarding & Styling:** Includes a Python WebKit2 First-Boot Welcome hub (`welcome.py`), matching `swaync` notifications, `kitty` terminal config, and the `Adwaita-AMOLED` GTK theme.
* **Weather Integration:** Works out of the box via `wttr.in` (`curl`), with optional [`linecast`](https://github.com/ashuttl/linecast) support (`pipx install linecast && linecast icons emoji`) for rich tooltips and an interactive terminal forecast on click.
* **System Monitor (`Ctrl+Shift+Escape`):** Launches `btm` (bottom) if available, falling back automatically to `btop`.

## Installation
> **Wayland Edition (SwayFX)** • Prefer X11? Check out my i3-wm desktop environment at **[tonuraduandrei/obsidian-i3-de](https://github.com/tonuraduandrei/obsidian-i3-de)**

### Standard Install
```bash
git clone https://github.com/tonuraduandrei/Obsidian-Sway-DE.git
cd Obsidian-Sway-DE
chmod +x install.sh
./install.sh
```
*(Existing folders in `~/.config` are backed up automatically to `~/.config-backup-<timestamp>`.)*

### Installer Flags
* **Include `gtklock` & Themes:** `./install.sh --with-gtklock`
* **Skip SwayFX Compilation:** `./install.sh --skip-swayfx-build`

### Uninstall

Remove the desktop configs, restore your latest `~/.config-backup-<timestamp>`, and reset session defaults:

```bash
cd Obsidian-Sway-DE
./uninstall.sh
```

#### Uninstaller Flags
* **Remove `gtklock` & Modules:** `./uninstall.sh --remove-gtklock`
* **Remove `SwayFX` & `SceneFX`:** `./uninstall.sh --remove-swayfx`
* **Full Cleanup (Both Flags):** `./uninstall.sh --remove-gtklock --remove-swayfx`


## License

Licensed under the [MIT License](LICENSE).
