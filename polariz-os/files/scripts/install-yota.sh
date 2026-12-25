#!/usr/bin/env bash
# Bundles Y.O.T.A. into /usr/lib/yota inside the immutable OS image.
# NOTE: On Fedora Atomic / bootc, /opt is a symlink to /var/opt and is NOT
# atomically updated across image rebases — /usr/lib/yota persists cleanly.
set -ouex pipefail

YOTA_REPO="https://github.com/INJAN-STUDIO/YOTA.git"
YOTA_BRANCH="main"
YOTA_DIR="/usr/lib/yota"

echo "Installing Y.O.T.A. from ${YOTA_REPO} (branch: ${YOTA_BRANCH})..."

if ! command -v git >/dev/null 2>&1; then
  echo "ERROR: git is required to fetch Y.O.T.A." >&2
  exit 1
fi

rm -rf "${YOTA_DIR}"

if git clone --depth 1 --branch "${YOTA_BRANCH}" "${YOTA_REPO}" "${YOTA_DIR}"; then
  # Drop git history to keep the OS image compact
  rm -rf "${YOTA_DIR}/.git"

  # Build an isolated Python venv when requirements.txt is present
  if [[ -f "${YOTA_DIR}/requirements.txt" ]]; then
    python3 -m venv --system-site-packages "${YOTA_DIR}/.venv"
    "${YOTA_DIR}/.venv/bin/pip" install --no-cache-dir --upgrade pip
    "${YOTA_DIR}/.venv/bin/pip" install --no-cache-dir -r "${YOTA_DIR}/requirements.txt"
  fi

  chmod -R a+rX "${YOTA_DIR}"
  echo "Y.O.T.A. bundled into ${YOTA_DIR}."
else
  echo "WARNING: Could not clone ${YOTA_REPO}. If the repo is private, make it public or pass a deploy token in BlueBuild CI." >&2
  echo "WARNING: Skipping Y.O.T.A. bundle for now; /usr/bin/yota and org.polariz.yota.desktop remain installed." >&2
fi

if [[ -f /usr/bin/yota ]]; then
  chmod 0755 /usr/bin/yota
fi
