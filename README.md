# Caelestia SDDM

A minimal SDDM login theme built around a warm editorial login panel, an oversized variable-font clock, your portrait, and daily quotes.

![Preview](preview.jpg)

---

## ✨ Features

- **Dedicated login panel:** A pop-out portrait, username switcher, steady password field, reveal/clear actions, session selection, and Caps Lock/error feedback.
- **Clock and date:** Variable-font clock with 12/24-hour switching from the top appearance controls.
- **Daily quotes:** Click the quote in the artwork panel to cycle to a new one.
- **Coordinated motion:** Staggered entrance, sliding/fading quote changes, panel highlight sweeps, spring hover responses, portrait tilt, a slow orbital accent, and gentle pointer-driven wallpaper movement.
- **Grouped controls:** Clock format, wallpaper dimming, and Focus mode above the login panel; sleep, reboot, and power off below it. Reboot and power off require confirmation.
- **Focus mode:** Smoothly hides the quote while keeping login and all controls available. Set `layout=minimal` to start in Focus mode, or `layout=bento` to show the full layout.
- **Adaptive scaling:** The composition scales together across laptop and HiDPI displays. Software rendering keeps the portrait visible without shader effects.
- **Personal assets:** Existing wallpaper and avatar support, optional video backgrounds (`backgroundVideoEnabled=true`), and setup through `./install.sh`.

### Keyboard controls

Type to enter your password; Enter submits, Esc clears or dismisses, and Ctrl+Backspace clears the full password. Use ↑/↓ to select a session, ←/→ to switch users, and Tab/Shift+Tab to focus power buttons.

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
