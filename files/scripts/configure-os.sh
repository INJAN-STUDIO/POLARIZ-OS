#!/usr/bin/env bash
# Post-overlay configuration script executed during BlueBuild image build.
set -ouex pipefail

echo "Configuring Polariz-Lite (polariz-lite)..."

# 1. Ensure custom Btrfs remount script is executable
if [[ -f /usr/bin/btrfs-resilient-remount.sh ]]; then
  chmod 0755 /usr/bin/btrfs-resilient-remount.sh
fi

# 2. Replace user-visible OS branding in /usr/lib/os-release (keeps ID_LIKE=fedora for compatibility)
if [[ -f /usr/lib/os-release ]]; then
  sed -i 's#^NAME=.*#NAME="Polariz-Lite"#' /usr/lib/os-release
  sed -i 's#^PRETTY_NAME=.*#PRETTY_NAME="Polariz-Lite"#' /usr/lib/os-release
  sed -i 's#^LOGO=.*#LOGO="polariz-logo-icon"#' /usr/lib/os-release
  grep -q '^LOGO=' /usr/lib/os-release || echo 'LOGO="polariz-logo-icon"' >> /usr/lib/os-release
  sed -i 's#^HOME_URL=.*#HOME_URL="https://github.com/INJAN-STUDIO/POLARIZ-LITE"#' /usr/lib/os-release
  sed -i 's#^SUPPORT_URL=.*#SUPPORT_URL="https://github.com/INJAN-STUDIO/POLARIZ-LITE"#' /usr/lib/os-release
  sed -i 's#^DOCUMENTATION_URL=.*#DOCUMENTATION_URL="https://github.com/INJAN-STUDIO/POLARIZ-LITE"#' /usr/lib/os-release
  sed -i 's#^BUG_REPORT_URL=.*#BUG_REPORT_URL="https://github.com/INJAN-STUDIO/POLARIZ-LITE/issues"#' /usr/lib/os-release
  sed -i 's#^DEFAULT_HOSTNAME=.*#DEFAULT_HOSTNAME="polariz-lite"#' /usr/lib/os-release
  grep -q '^VENDOR_NAME=' /usr/lib/os-release && sed -i 's#^VENDOR_NAME=.*#VENDOR_NAME="INJAN"#' /usr/lib/os-release || echo 'VENDOR_NAME="INJAN"' >> /usr/lib/os-release
  grep -q '^VARIANT=' /usr/lib/os-release && sed -i 's#^VARIANT=.*#VARIANT="Polariz-Lite"#' /usr/lib/os-release || echo 'VARIANT="Polariz-Lite"' >> /usr/lib/os-release
fi

# 2a. Replace terminal login greetings (/etc/issue & /etc/motd*) so Fedora branding never appears in TTY/SSH
printf 'Welcome to Polariz-Lite.\n\n' > /etc/issue
printf 'Welcome to Polariz-Lite.\n' > /etc/issue.net
mkdir -p /etc/motd.d
rm -f /etc/motd.d/*kinoite* /etc/motd.d/*fedora* /etc/motd.d/*silverblue* 2>/dev/null || true
printf 'Welcome to Polariz-Lite.\n' > /etc/motd.d/00-polariz

# 2b. Replace remaining Fedora logo files in pixmaps & hicolor icons with Polariz logo
if [[ -f /usr/share/pixmaps/polariz-logo.png ]]; then
  for target in \
    /usr/share/pixmaps/fedora-logo.png \
    /usr/share/pixmaps/fedora-logo-small.png \
    /usr/share/pixmaps/fedora-logo-sprite.png \
    /usr/share/pixmaps/fedora-gdm-logo.png \
    /usr/share/pixmaps/system-logo-white.png \
    /usr/share/pixmaps/poweredby.png; do
    cp -f /usr/share/pixmaps/polariz-logo.png "$target" || true
  done
  for size_dir in /usr/share/icons/hicolor/*/apps; do
    [[ -d "$size_dir" ]] || continue
    for icon_name in polariz-logo-icon.png fedora-logo-icon.png start-here-fedora.png; do
      cp -f /usr/share/pixmaps/polariz-logo.png "$size_dir/$icon_name" || true
    done
  done
  gtk-update-icon-cache -q -f /usr/share/icons/hicolor 2>/dev/null || true
fi

# 3. Validate TuneD profile directories exist
for profile in resilient-ac resilient-battery; do
  if [[ ! -f "/etc/tuned/${profile}/tuned.conf" ]]; then
    echo "ERROR: Missing TuneD profile /etc/tuned/${profile}/tuned.conf" >&2
    exit 1
  fi
done

# 4. Ensure LibreOffice AutoRecovery XML is present for RPM installs & create user profile directory
if [[ -f /etc/libreoffice/registry/resilient-autosave.xcu ]]; then
  chmod 0644 /etc/libreoffice/registry/resilient-autosave.xcu
fi
mkdir -p /etc/skel/.config/libreoffice/4/user

# 5. Disable automatic PackageKit/Discover background downloads on metered links
mkdir -p /etc/xdg
cat > /etc/xdg/DiscoverNotifierrc <<'EOF'
[Update]
UpdateInterval=604800
UseUnattendedUpdates=false
EOF

# 6. Note earlyoom defaults (gentle memory protection for Budget 4–8 GB RAM)
if [[ -f /etc/default/earlyoom ]]; then
  sed -i 's#^EARLYOOM_ARGS=.*#EARLYOOM_ARGS="-r 60 -m 5 -s 10 --avoid ^(plasmashell|kwin_wayland|systemd)$"#' /etc/default/earlyoom
fi

# 7. Polariz Glass v12.1 system-wide checks, permissions & icon cache
if [[ -f /usr/bin/polariz-first-login.sh ]]; then
  chmod 0755 /usr/bin/polariz-first-login.sh
fi
if [[ -f /usr/share/plasma/plasmoids/org.polariz.launchpad/contents/code/apps.py ]]; then
  chmod 0755 /usr/share/plasma/plasmoids/org.polariz.launchpad/contents/code/apps.py
fi
if [[ -d /usr/share/icons/Polariz ]]; then
  gtk-update-icon-cache -q -f /usr/share/icons/Polariz 2>/dev/null || true
fi
for dep in python3 gio; do
  if ! command -v "$dep" >/dev/null 2>&1; then
    echo "WARNING: Polariz Launchpad requires $dep" >&2
  fi
done

# 8. Validate and activate Polariz Plymouth boot theme (baked into initramfs by type: initramfs)
if [[ -f /usr/share/plymouth/themes/polariz/polariz.plymouth ]]; then
  for asset in polariz.script injan.png logo.png; do
    if [[ ! -f "/usr/share/plymouth/themes/polariz/${asset}" ]]; then
      echo "ERROR: Missing Plymouth asset ${asset}" >&2
      exit 1
    fi
  done
  plymouth-set-default-theme polariz
fi

# 9. Ensure custom Polariz-Lite Welcome wizard is executable
if [[ -f /usr/bin/polariz-welcome ]]; then
  chmod 0755 /usr/bin/polariz-welcome
fi
if [[ -f /usr/bin/yota ]]; then
  chmod 0755 /usr/bin/yota
fi
# 10. Ensure active resilience & Software Update scripts are executable
for helper in polariz-home-snapshot polariz-power-watch polariz-setup-ups polariz-software-update; do
  if [[ -f "/usr/bin/${helper}" ]]; then
    chmod 0755 "/usr/bin/${helper}"
  fi
done
for uhelper in polariz-update-check polariz-update-apply polariz-lan-share polariz-lan-discover polariz-lan-toggle; do
  if [[ -f "/usr/libexec/${uhelper}" ]]; then
    chmod 0755 "/usr/libexec/${uhelper}"
  fi
done
if [[ -f /usr/bin/polariz-export-os-update ]]; then
  chmod 0755 /usr/bin/polariz-export-os-update
fi
mkdir -p /var/lib/polariz-update /var/lib/polariz-share/os
chmod 0755 /var/lib/polariz-update /var/lib/polariz-share /var/lib/polariz-share/os

echo "Polariz-Lite configuration complete."
