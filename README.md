# Caelestia SDDM

A minimal SDDM login theme with an asymmetric layout built around a compact floating login, an oversized variable-font clock, your portrait, and daily quotes.

![Caelestia login screen with the Volcanic Landscape wallpaper](preview-volcanic.jpg)

---

## ✨ Features

- **Amber accents:** The portrait ring, password action, focus borders, and clock minutes use warm amber.
- **Login feedback:** The portrait gently pulses during authentication. On success, the controls fade out while the wallpaper zooms slightly. SDDM may close the greeter before the transition finishes.
- **Keyboard layout:** The current layout appears above the password field. Click it to cycle layouts when SDDM supports switching.
- **Low battery:** System batteries at 20% or below show a warning and charging status, refreshed every 30 seconds. Missing battery data and peripheral batteries stay hidden.
- **Reduced motion:** Set `reducedMotion=true` in `theme.conf` to disable entrance motion, wallpaper animation/video, portrait movement, quote transitions, and the animated login handoff.

- **Floating login:** A pop-out portrait, username switcher, steady password field, reveal/clear actions, session selection, and Caps Lock/error feedback.
- **Clock and date:** Variable-font clock with 12/24-hour switching by clicking the clock.
- **Daily quotes:** Click the quote below the clock to cycle to a new one.
- **Coordinated motion:** Staggered entrance, sliding/fading quote changes, spring hover responses, portrait tilt, and gentle pointer-driven wallpaper movement.
- **Power dock:** Sleep, reboot, and power off beneath the login form. Reboot and power off require confirmation.
- **Minimal preset:** Hides the quote while keeping login and power controls available. Set `layout=minimal` to hide the quote, or `layout=bento` to show the full layout.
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

- **Card Size / Scaling:** Edit `cardScale` in `theme.conf` (e.g. `1.0` default; maximum `1.08` keeps controls on screen)
- **Wallpaper:** Replace `assets/background.jpg` or re-run `./install.sh`
- **Avatar:** Replace `assets/avatar.jpg` or re-run `./install.sh`
- **Palette:** Edit the `ink` and `light` palettes in `Main.qml`. The layout uses these warm colors independently of the synced legacy palette in `theme.conf`.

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

## Development checks

With PySide6 installed, run `python tests/check_theme.py` and
`python tests/check_theme.py --reduced-motion`. These run offscreen with mock SDDM
and keyboard models and temporary battery fixtures; they never authenticate or
perform system power actions.

The keyboard indicator uses the [SDDM keyboard API](https://github.com/sddm/sddm/wiki/Theming).
Battery monitoring uses Linux `/sys/class/power_supply` and Qt's FolderListModel;
local-file access is enabled by the included preview/install setup.
