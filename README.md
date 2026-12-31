# Polariz-Lite

Power-resilient, low-data Fedora Kinoite desktop for low-end PCs · Polariz OS family.

## Image Summary

- **Base Image:** `ghcr.io/blue-build/base-images/fedora-kinoite:gts`
- **Target Image URI:** `ghcr.io/injan-studio/polariz-lite:gts`
- **Desktop Environment:** KDE Plasma (dark · Aurora Cyan · top-and-dock)
- **Target Hardware:** Budget 4–8 GB RAM (4–8 GB RAM · Dual/Quad core · HDD or budget SSD)
- **Power-Loss Resilience:**
  - `resilient-ac`: `vm.laptop_mode=0`, 1.5s writeback, 64 MB dirty cap, `kernel.nmi_watchdog=0`
  - `resilient-battery`: UPS-mode battery tuning + clean PowerOff at 10% battery
  - Btrfs boot remount service: `commit=5,noatime,compress=zstd:1`
  - LibreOffice AutoRecovery every 1 min + Firefox session restore
  - Atomic update policy: `check` (prevents surprise data drain)

## Repository Layout

- `recipes/recipe.yml` — Main BlueBuild recipe (`:gts` / `:latest`)
- `recipes/recipe-testing.yml` — Staging recipe for unapproved Fedora updates (`:testing`)
- `files/system/` — Files overlaid directly onto `/` in the OS image
- `files/scripts/configure-os.sh` — Build-time branding & validation script
- `.github/workflows/build.yml` — Builds & signs when you push changes to `main`
- `.github/workflows/check-fedora-update.yml` — Weekly Fedora check (builds `:testing` & alerts your phone)
- `.github/workflows/promote-fedora-update.yml` — Reply `/approve` on the alert issue to publish `:testing` to `:gts`
- `.github/workflows/iso.yml` — On-demand cloud ISO builder (saves local bandwidth)

## Next Steps

1. Generate signing keys with `cosign generate-key-pair` (press Enter twice to leave the password blank).
2. Add `cosign.key` contents as the GitHub repository secret `SIGNING_SECRET`.
3. Commit `cosign.pub` to the root of this repository.
4. Run the **Build Polariz-Lite BlueBuild Image** workflow on GitHub Actions.
5. Build a bootable ISO with `bluebuild generate-iso --iso-name polariz-lite.iso image ghcr.io/injan-studio/polariz-lite:gts` or via https://workshop.blue-build.org/.
