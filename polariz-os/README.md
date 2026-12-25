# POLARIZ OS

Power-resilient, low-data Fedora Kinoite desktop built for intermittent grids.

## Image Summary

- **Base Image:** `ghcr.io/blue-build/base-images/fedora-kinoite:gts`
- **Target Image URI:** `ghcr.io/injan-studio/polariz-os:gts`
- **Desktop Environment:** KDE Plasma (dark · Aurora Cyan · top-and-dock)
- **Target Hardware:** Mixed Fleet (4–16 GB RAM · Older office PCs & modern laptops)
- **Power-Loss Resilience:**
  - `resilient-ac`: `vm.laptop_mode=0`, 1.5s writeback, 64 MB dirty cap, `kernel.nmi_watchdog=0`
  - `resilient-battery`: UPS-mode battery tuning + clean PowerOff at 10% battery
  - Btrfs boot remount service: `commit=5,noatime,compress=zstd:1`
  - LibreOffice AutoRecovery every 1 min + Firefox session restore
  - Atomic update policy: `check` (prevents surprise data drain)

## Repository Layout

- `recipes/recipe.yml` — Main BlueBuild recipe
- `files/system/` — Files overlaid directly onto `/` in the OS image
- `files/scripts/configure-os.sh` — Build-time branding & validation script
- `.github/workflows/build.yml` — Weekly signed GitHub Actions build
- `.github/workflows/iso.yml` — On-demand cloud ISO builder (saves local bandwidth)

## Next Steps

1. Generate signing keys with `cosign generate-key-pair` (press Enter twice to leave the password blank).
2. Add `cosign.key` contents as the GitHub repository secret `SIGNING_SECRET`.
3. Commit `cosign.pub` to the root of this repository.
4. Run the **Build POLARIZ OS BlueBuild Image** workflow on GitHub Actions.
5. Build a bootable ISO with `bluebuild generate-iso --iso-name polariz-os.iso image ghcr.io/injan-studio/polariz-os:gts` or via https://workshop.blue-build.org/.
