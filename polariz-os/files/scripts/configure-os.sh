#!/usr/bin/env bash
# Post-overlay configuration script executed during BlueBuild image build.
set -ouex pipefail

echo "Configuring POLARIZ OS (polariz-os)..."

# 1. Ensure custom Btrfs remount script is executable
if [[ -f /usr/bin/btrfs-resilient-remount.sh ]]; then
  chmod 0755 /usr/bin/btrfs-resilient-remount.sh
fi

# 2. Apply safe remix metadata in /etc/os-release (keeps ID_LIKE=fedora for compatibility)
if [[ -f /usr/lib/os-release ]]; then
  sed -i 's#^NAME=.*#NAME="POLARIZ OS"#' /usr/lib/os-release
  sed -i 's#^PRETTY_NAME=.*#PRETTY_NAME="POLARIZ OS (Powered by Fedora Kinoite GTS)"#' /usr/lib/os-release
  sed -i 's#^HOME_URL=.*#HOME_URL="https://github.com/INJAN-STUDIO/POLARIZ-OS"#' /usr/lib/os-release
  sed -i 's#^BUG_REPORT_URL=.*#BUG_REPORT_URL="https://github.com/INJAN-STUDIO/POLARIZ-OS/issues"#' /usr/lib/os-release
  sed -i 's#^DEFAULT_HOSTNAME=.*#DEFAULT_HOSTNAME="polariz-os"#' /usr/lib/os-release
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

# 6. Note earlyoom defaults (gentle memory protection for Mixed Fleet)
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

# 9. Ensure custom POLARIZ OS Welcome wizard is executable
if [[ -f /usr/bin/polariz-welcome ]]; then
  chmod 0755 /usr/bin/polariz-welcome
fi
if [[ -f /usr/bin/yota ]]; then
  chmod 0755 /usr/bin/yota
fi
# 10. Ensure active resilience scripts are executable
for helper in polariz-home-snapshot polariz-power-watch polariz-setup-ups; do
  if [[ -f "/usr/bin/${helper}" ]]; then
    chmod 0755 "/usr/bin/${helper}"
  fi
done

echo "POLARIZ OS configuration complete."
