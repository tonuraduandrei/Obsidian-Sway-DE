# Obsidian Sway DE

A Wayland successor to [obsidian-i3-de](https://github.com/tonuraduandrei/obsidian-i3-de), delivering an **AMOLED black (`#080510`)** and **neon purple (`#9D4EDD` / `#C77DFF`)** desktop environment built on **SwayFX**, **Waybar**, **Rofi**, and **swaync**.

## Screenshots

![Desktop Overview](screenshots/desktop.png)
![Rofi Launcher](screenshots/rofi.png)

## Supported Distributions

* **Debian / Ubuntu / Mint (`apt`):** Installs Wayland dependencies automatically and compiles SwayFX 0.6.2 + SceneFX 0.5 from source.
* **Arch / EndeavourOS / CachyOS (`pacman`):** Installs official packages and pulls `swayfx` via `yay` or `paru`.
* **RHEL / Fedora / Nobara (`dnf`):** Installs dependencies and enables the `swayfx/swayfx` Copr repository.
* **Manual Setup:** See [DEPENDENCIES.md](DEPENDENCIES.md) for package names on other Linux distributions.

## Core Components & Features

* **Compositor & Tiling (`SwayFX`):** Rounded corners, blur, shadows, custom grid-snapping scripts (`float-grid.py`, `snap-grid.py`), screen capture (`record.sh`), and region screenshots (`screenshot.sh`).
* **Top Bar (`Waybar`):** Interactive modules for live battery stats & passwordless 80% charge threshold toggling (`battery.sh` / `bat-limit.sh` — **right-click** to toggle 80% conservation mode with boot/suspend persistence via `udev` + `systemd`), power profiles (`power-status.sh`), recording status (`rec-status.sh`), and live weather (`weather.sh`).
* **Interactive Menus (`Rofi`):** Unified menus for Wi-Fi (`wifi.sh`), Bluetooth (`bluetooth.sh`), Power (`powermenu.sh`), Audio (`volumeslider.sh`), Wallpapers (`wallpaper.sh`), System Maintenance (`maintenance.sh`), and a searchable Keybind Cheatsheet (`keybinds.py`).
* **Lockscreen (`swaylock` / optional `gtklock`):** Uses `swaylock` by default, or installs `gtklock` with four custom CSS themes (`amoled-minimal`, `cyber-crimson`, `neon-terminal`, `obsidian-glass`) when passed `--with-gtklock`.
* **Login Manager (optional `SDDM` + `Pixie`):** Installs SDDM with the Material You [Pixie SDDM](https://github.com) theme (auto-synced to your Obsidian wallpaper and neon-purple palette) when passed `--with-sddm-pixie`.
* **Onboarding & Styling:** Includes a Python WebKit2 First-Boot Welcome hub (`welcome.py`), matching `swaync` notifications, `kitty` terminal config, and the `Adwaita-AMOLED` GTK theme.
* **Weather Integration:** Works out of the box via `wttr.in` (`curl`), with optional [`linecast`](https://github.com/ashuttl/linecast) support (`pipx install linecast && linecast icons emoji`) for rich tooltips and an interactive terminal forecast on click.
* **System Monitor (`Ctrl+Shift+Escape`):** Launches `btm` (bottom) if available, falling back automatically to `btop`.
* **Standalone MPRIS Media Popup (`media-popup.py` / `media-pill.sh`):** Compact 35-character Waybar pill with rich multi-line hover tooltips (full title, artist, album, and player status) that opens a floating `gtk-layer-shell` media card on **left-click**—featuring rounded album art, a center-cropped blurred backdrop, playback controls, and an interactive drag-to-seek progress scrubber.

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
* **Full Suite (SwayFX + `gtklock` + SDDM Pixie):** `./install.sh --all`
* **Include `gtklock` & Themes:** `./install.sh --with-gtklock`
* **Include SDDM + Pixie Login Theme:** `./install.sh --with-sddm-pixie`
* **Skip SwayFX Compilation:** `./install.sh --skip-swayfx-build`

### Uninstall

Remove the desktop configs, restore your latest `~/.config-backup-<timestamp>`, clean up battery `udev`/`systemd` hooks (restoring the 100% hardware charge cap), and reset session defaults:

```bash
cd Obsidian-Sway-DE
./uninstall.sh
```

#### Uninstaller Flags
* **Full Cleanup (SwayFX + `gtklock` + SDDM Pixie):** `./uninstall.sh --all`
* **Remove `gtklock` & Modules:** `./uninstall.sh --remove-gtklock`
* **Remove `SwayFX` & `SceneFX`:** `./uninstall.sh --remove-swayfx`
* **Remove Pixie SDDM Theme & Restore Previous DM:** `./uninstall.sh --remove-sddm-pixie`

## License

Licensed under the [MIT License](LICENSE).
