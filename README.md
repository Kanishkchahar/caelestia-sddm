# Caelestia SDDM

A modern, Hyprland-inspired frosted-glass SDDM login theme with neutral translucent panels, subtle white outlines, a 3D pop-out avatar, floating dashboard widgets, fluid spring animations, and adaptive HiDPI scaling.

![Preview](preview.jpg)

---

## ✨ Features

- **Hyprland-Inspired Glass UI:** Blurred, neutral translucent panels that pick up the wallpaper colors, with subtle white outlines and responsive spring hover animations.
- **3D Pop-Out Avatar:** Transparent cutout portrait popping out of a frosted squircle/circle backdrop (`assets/avatar-cutout.png`, with automatic fallback to `avatar.jpg`). Click the avatar or quick toggle to switch between **Squircle** and **Circle**.
- **Hero Clock & Date:** Variable-font clock with dynamic greeting (`GOOD MORNING/AFTERNOON/EVENING/NIGHT`), live seconds, and click-to-toggle `12H / 24H` mode.
- **4-Corner Bento Widgets:**
  - **Top-Left:** System status pill (hostname, clickable keyboard layout switcher, live `CAPS` indicator) + **Year Progress** card.
  - **Bottom-Left:** Interactive **Calendar** (month navigation + date selection) + **`caelestiafetch.sh`** (WM, user, OS, hostname, and interactive theme palette inspector).
  - **Top-Right:** Clickable **Keyboard Hints** pill (`Enter`, `Esc`, `↑↓`) + **Analog & Digital Clock** card.
  - **Bottom-Right:** **Quick Controls** (day progress bar + `12H/24H`, `Blur`, `Pulse` cascading wave, and `Squircle/Circle` toggles), **Dynamic Quotes** (`config/quotes.json` with smooth crossfade), and **Power Dock** (`Sleep`, `Reboot`, `Power` with 2-step confirmation).
- **Direct Login & Adaptive HiDPI Scaling:** Ready for typing immediately on load and scales cleanly across 1080p, 1440p, and 4K displays (`layout=bento` or `layout=minimal`).
- **Custom Wallpaper, Video & Avatar:** Supports static wallpapers, optional video backgrounds (`backgroundVideoEnabled=true`), and interactive setup via `./install.sh`.

---

## 🚀 Installation

```bash
git clone https://github.com/Kanishkchahar/caelestia-sddm.git
cd caelestia-sddm
./install.sh
```

The installer will interactively prompt you to:
1. **Choose a wallpaper** — enter the path to any image, or press Enter for the default
2. **Choose a profile picture** — enter the path to your avatar, or press Enter for the default

It automatically checks and installs dependencies, fonts, SDDM configuration, and permissions.

---

## 🔄 Quick Update

If you already have the theme installed and just want to update the theme files without re-selecting your wallpaper or avatar:

```bash
./install.sh update
```

---

## 🖥️ Preview Without Rebooting

Test the theme in a preview window anytime:

```bash
./install.sh preview
```

---

## 🎨 Customization

After installation, customize your setup anytime:

- **Card Size / Scaling:** Edit `cardScale` in `theme.conf` (e.g. `1.0` default, adjust higher or lower to taste)
- **Wallpaper:** Replace `assets/background.jpg` or re-run `./install.sh`
- **Avatar:** Replace `assets/avatar.jpg` or re-run `./install.sh`
- **Colors & Blur:** Tweak blur amounts, opacities, and palette colors in `theme.conf`

---

## 🗑️ Uninstall

To remove the theme and restore previous SDDM configuration:

```bash
./install.sh uninstall
```

---

## 📦 Requirements

- **Display Manager:** `sddm`
- **Qt6 Packages:** `qt6-declarative`, `qt6-5compat`, `qt6-svg`, `qt6-multimedia`
- **Fonts:**
  - `ttf-material-symbols-variable`
  - `ttf-roboto`
  - `ttf-cascadia-code-nerd`
  - `ttf-rubik-vf` (optional/recommended)

> All dependencies are automatically checked and installed by `./install.sh` on Arch Linux.
