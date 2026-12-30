# Obsidian Sway DE — Package Dependencies

`install.sh` automatically installs all required packages across **Debian/Ubuntu/Linux Mint (`apt`)**, **Arch Linux (`pacman`)**, and **RHEL/Fedora (`dnf`)**. For manual installations on other Wayland distributions, install the equivalents below.

## Core Compositor & Session
- **swayfx** (`0.6.2+`) & **scenefx** (`0.5+`) — Wayland compositor with rounded corners, Kawase blur, and drop shadows (`install.sh` installs via AUR on Arch, Copr on Fedora, and compiles from source on Debian/Ubuntu/Mint)
- **swaybg** — Wallpaper daemon
- **swayidle** — Idle timer & automatic screen lock daemon (`10m` lock, `12m` DPMS off)
- **xdg-desktop-portal-wlr** — Wayland screen-sharing & portal integration

## Bar, Launcher, Notifications & Lockscreen
- **waybar** — Glassmorphic floating-pill top status bar (uses `SIGRTMIN+8` for instant battery threshold updates)
- **rofi** (`rofi-wayland` on Arch/Fedora) — Application launcher, clipboard menu, power menu, network/Bluetooth menus, and visual grids
- **sway-notification-center** (`swaync`) — Pill-shaped toast notifications and slide-out Quick Settings Control Center
- **swaylock** — Default lightweight Wayland lockscreen
- **gtklock** + `userinfo`, `playerctl`, and `powerbar` modules *(Optional via `--with-gtklock` / `--all`)* — CSS-themed Wayland lockscreen (`install.sh` installs via package manager/AUR or compiles from source when `--with-gtklock` is passed)

## Terminal, File Manager & Utilities
- **kitty** — GPU-accelerated translucent terminal (`0.86` opacity)
- **nemo** — File manager
- **btop** — Interactive resource monitor (`btm` is also supported automatically if installed)
- **cliphist** & **wl-clipboard** — Wayland clipboard history manager
- **grim** & **slurp** — Fullscreen and region screenshot capture
- **wf-recorder** — Hardware VA-API (`h264_vaapi`) and `libx264` screen recorder
- **brightnessctl**, **pavucontrol**, **playerctl** — Backlight, audio, and MPRIS media controls
- **nwg-displays** & **lxappearance** — Graphical monitor layout and GTK theme configuration
- **network-manager** (`nmcli`) & **bluez** (`bluetoothctl`) — CLI backends for the Rofi Wi-Fi and Bluetooth popups
- **python3**, **python3-gi** (`python-gobject`), **python3-cairo** (`python-cairo`), **python3-pil** (`python-pillow`), **gir1.2-gtklayershell-0.1** (`gtk-layer-shell`), **gir1.2-webkit2-4.1** (`webkit2gtk-4.1`) — Runtime for the standalone MPRIS media popup, First-Boot Welcome Hub, keybindings parser, grid snapping, and wallpaper preview generator
- **fonts-jetbrains-mono**, **fonts-font-awesome**, & **fonts-noto-color-emoji** — UI, status bar iconography, and color emoji rendering
- **udev & systemd** *(built-in)* — Used by `99-obsidian-battery.rules` and `obsidian-battery-limit.service` to enable passwordless 80%/100% battery charge threshold toggling and boot/suspend persistence (requires laptop kernel support for `/sys/class/power_supply/BAT*/charge_control_end_threshold`)
- **python3**, **python3-gi** (`python-gobject`), **python3-cairo** (`python-cairo`), **python3-pil** (`python-pillow`), **gir1.2-gtklayershell-0.1** (`gtk-layer-shell`), **gir1.2-webkit2-4.1** (`webkit2gtk-4.1`) — Runtime for the standalone MPRIS media popup, First-Boot Welcome Hub, keybindings parser, grid snapping, and wallpaper preview generator

## Optional: SDDM + Pixie Login Theme (`--with-sddm-pixie` / `--all`)
- **sddm** & **git** — Display manager and theme repository fetcher
- **Qt6 QML Modules (Modern Distros):** `qml6-module-qtquick-controls`, `qml6-module-qtquick-layouts`, `qml6-module-qtquick-effects`, `qml6-module-qt5compat-graphicaleffects`, `libqt6svg6` (Debian/Ubuntu/Mint) · `qt6-svg`, `qt6-declarative`, `qt6-5compat` (Arch/Fedora)
- **Qt5 QML Modules (Legacy LTS):** `qml-module-qtgraphicaleffects`, `qml-module-qtquick-controls2`, `libqt5svg5`
