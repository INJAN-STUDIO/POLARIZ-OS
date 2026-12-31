# Polariz Glass v12.1 — System-Wide Integration Guide

All readable **Polariz Glass v12.1** source files (SVG icons, Aurorae window decorations,
Plasma theme, color scheme, `org.polariz.desktop`, `org.polariz.launchpad`,
`org.polariz.shoredock`, and Splash QML) are **already bundled automatically** inside
your exported ZIP under `files/system/usr/share/`!

## 1. Remaining binary files to copy from `Polariz Glass theme v12.1.zip`

The uploaded source dump could not contain binary images/audio/cursors. Copy these
remaining files from your original theme zip into your repository before building:

- `cursor-theme/Polariz-Black/cursors/*` → `files/system/usr/share/icons/Polariz-Black/cursors/` *(falls back to `breeze_cursors` until copied)*
- `icons/polariz-menu-{48,128,256}.png` → `files/system/usr/share/icons/hicolor/{48,128,256}x{48,128,256}/apps/polariz-menu.png`
- `org.polariz.desktop/contents/previews/{fullscreenpreview.jpg,preview.png}` → `files/system/usr/share/plasma/look-and-feel/org.polariz.desktop/contents/previews/`
- `org.polariz.desktop/contents/splash/{boot.wav,f0.jpg..f129.jpg}` → `files/system/usr/share/plasma/look-and-feel/org.polariz.desktop/contents/splash/`
- `wallpapers/Polariz-Daylight/contents/images/*` → `files/system/usr/share/wallpapers/Polariz-Daylight/contents/images/`
- `wallpapers/Polariz-Ice/contents/images/*` → `files/system/usr/share/wallpapers/Polariz-Ice/contents/images/`
- `wallpapers/Polariz-Shore/contents/screenshot.jpg` (optional preview for **Polariz Warm Colors**; `Polariz-Bears`, `Polariz-LockScreen`, and `Polariz-Shore` `1920x1080.jpg` are already bundled!)

## 2. Already configured automatically

- **Global theme ID:** `org.polariz.desktop` with `Polariz.colors`, `Polariz-Glass` Plasma style & Aurorae decoration, `Polariz` icons, and `Polariz-Black` cursor manifest.
- **KWin Wayland layering:** `/etc/xdg/kwinrulesrc` keeps `Polariz Launchpad` above panels and out of taskbar/pager/switcher.
- **KWin blur clarity:** `BlurStrength=10` and `NoiseStrength=1` in `kwinrc` with active frosted-glass blur masks on **all** panels (`panel-background.svg`: top bar, Shore Dock capsule, side panels) and popups (`dialogs/background.svg`).
- **Non-floating top panel** (`floating=0`, height `40`, full frosted blur) with Launchpad on the left + centered floating Shore Dock capsule (`height=92`, native frosted blur).
- **Launchpad dependencies** (`python3`, `glib2` for `gio`, `qt6-qttools` for `qdbus6`, `pipewire` for Wayland hover previews) installed via `dnf`.
- **Executable permissions:** `apps.py` and shell scripts are marked `chmod 0755` in both the ZIP export and `configure-os.sh`.
- **Stale icon protection:** `polariz-first-login.sh` clears `~/.icons/Polariz` and `~/.icons/Polariz-Black` on first login so the blue Dolphin icon (`#3fa8f0`) always wins.
- **Wallpaper default:** `Polariz-Bears (Polariz Bears)` (system-wide `/usr/share/wallpapers/`).
- **GPL-3.0 safety:** `import-whitesur.sh` and `tools/recolor_whitesur.py` are intentionally excluded.

## 3. Boot animation & splash status

- **Plymouth boot animation:** **Included!** (`polariz.plymouth`, `polariz.script`, `injan.png`, `logo.png` under `files/system/usr/share/plymouth/themes/polariz/`). `plymouth-plugin-script`, `plymouth-plugin-label`, and `type: initramfs` are enabled.
- **KDE Splash screen:** QML files (`Splash.qml`, `Sound.qml`) are included; copy `boot.wav` and `f0.jpg..f129.jpg` to complete the animation.

## 4. Optional Click & Typing Sounds
`click-sound-addon` (udev/sudo helper + 6 `.wav` files) is excluded by default for security. Copy it manually into `files/system/usr/share/sounds/polariz/` if desired.
