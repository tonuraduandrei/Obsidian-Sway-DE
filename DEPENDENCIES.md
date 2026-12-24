# Obsidian Sway DE — Package Dependencies

`install.sh` automatically installs all required packages on Debian/Ubuntu/Linux Mint (`apt`), Arch Linux (`pacman`), and Fedora (`dnf`). For manual installations on other Wayland distributions, install the equivalents below.

## Core Compositor & Session
- **swayfx** (`0.6.2+`) & **scenefx** (`0.5+`) — Wayland compositor with rounded corners, Kawase blur, and drop shadows (`install.sh` builds from source on Debian/Ubuntu/Mint)
- **swaybg** — Wallpaper daemon
- **swayidle** — Idle timer & automatic screen lock daemon (`10m` lock, `12m` DPMS off)
- **xdg-desktop-portal-wlr** — Wayland screen-sharing & portal integration

## Bar, Launcher, Notifications & Lockscreen
- **waybar** — Glassmorphic floating-pill top status bar
- **rofi** (Wayland-capable build) — Application launcher, clipboard menu, power menu, network/Bluetooth menus, and visual grids
- **sway-notification-center** (`swaync`) — Pill-shaped toast notifications and slide-out Quick Settings Control Center
- **gtklock** + `userinfo`, `playerctl`, and `powerbar` modules — CSS-themed Wayland lockscreen (`swaylock` kept as fallback)

## Terminal, File Manager & Utilities
- **kitty** — GPU-accelerated translucent terminal (`0.86` opacity)
- **nemo** — File manager
- **btop** — Interactive resource monitor
- **cliphist** & **wl-clipboard** — Wayland clipboard history manager
- **grim** & **slurp** — Fullscreen and region screenshot capture
- **wf-recorder** — Hardware VA-API (`h264_vaapi`) and `libx264` screen recorder
- **brightnessctl**, **pavucontrol**, **playerctl** — Backlight, audio, and MPRIS media controls
- **nwg-displays** & **lxappearance** — Graphical monitor layout and GTK theme configuration
- **network-manager** (`nmcli`) & **bluez** (`bluetoothctl`) — CLI backends for the Rofi Wi-Fi and Bluetooth popups
- **python3**, **python3-gi**, **python3-pil**, **gir1.2-webkit2-4.1** — Runtime for the First-Boot Welcome Hub, keybindings parser, grid snapping, and wallpaper preview generator
- **fonts-jetbrains-mono**, **fonts-font-awesome**, & **fonts-noto-color-emoji** — UI, status bar iconography, and color emoji rendering
