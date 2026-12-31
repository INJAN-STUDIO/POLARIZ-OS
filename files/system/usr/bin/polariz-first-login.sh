#!/usr/bin/env bash
# Runs once per new user to apply Polariz Glass v12.1 safely without touching
# any later user customizations.
set -euo pipefail

STAMP="$HOME/.config/.polariz-v12-applied"
[[ -f "$STAMP" ]] && exit 0

# Only run when the Polariz global theme package has been baked into /usr/share
if [[ ! -d /usr/share/plasma/look-and-feel/org.polariz.desktop ]]; then
  exit 0
fi

# Clean stale per-user icon copies that could override the blue Dolphin icon
rm -rf "$HOME/.icons/Polariz" "$HOME/.icons/Polariz-Black"

# Apply Polariz global theme + full Shoreline layout (non-floating top bar, Launchpad, Shore Dock, desktop widgets)
plasma-apply-lookandfeel -a org.polariz.desktop --resetLayout || lookandfeeltool --apply org.polariz.desktop --resetLayout || true
plasma-apply-colorscheme Polariz || true
plasma-apply-desktoptheme Polariz-Glass || true
plasma-apply-cursortheme Polariz-Black || true

# Apply configured desktop wallpaper (Polariz Bears (snowy valley))
WALLPAPER_DIR="/usr/share/wallpapers"
WALLPAPER_NAME="Polariz-Bears"
if [[ -d "$WALLPAPER_DIR/$WALLPAPER_NAME/contents/images" ]]; then
  plasma-apply-wallpaperimage "$WALLPAPER_DIR/$WALLPAPER_NAME" || true
elif [[ -d "$WALLPAPER_DIR/Polariz-Bears/contents/images" ]]; then
  plasma-apply-wallpaperimage "$WALLPAPER_DIR/Polariz-Bears" || true
fi

# Apply Polariz lock screen wallpaper (aurora lake tree)
if [[ -f "$WALLPAPER_DIR/Polariz-LockScreen/contents/images/1920x1080.jpg" ]]; then
  kwriteconfig6 --file kscreenlockerrc --group Greeter --key WallpaperPlugin "org.kde.image" || true
  kwriteconfig6 --file kscreenlockerrc --group Greeter --group Wallpaper --group org.kde.image --group General --key Image "file://$WALLPAPER_DIR/Polariz-LockScreen/contents/images/1920x1080.jpg" || true
  kwriteconfig6 --file kscreenlockerrc --group Greeter --group Wallpaper --group org.kde.image --group General --key PreviewImage "file://$WALLPAPER_DIR/Polariz-LockScreen/contents/images/1920x1080.jpg" || true
fi

# Clear stale Plasma SVG caches so Polariz-Glass frames and official Y.O.T.A. icon load fresh
rm -f "$HOME"/.cache/plasma-svgelements-Polariz* "$HOME"/.cache/plasma_theme_Polariz*
kbuildsycoca6 --noincremental >/dev/null 2>&1 || true
mkdir -p "$HOME/.config"
touch "$STAMP"
