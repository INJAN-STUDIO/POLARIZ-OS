#!/usr/bin/env bash
# Idempotently remount writable Btrfs mounts with commit=5, noatime, and zstd:1.
# Safe on atomic systems: skips non-Btrfs mounts and read-only composefs/sysroot mounts.
set -euo pipefail

DESIRED_OPTS="commit=5,noatime,compress=zstd:1"
SKIP_TARGETS=("/usr" "/sysroot/ostree/deploy")

should_skip() {
  local target="$1"
  for prefix in "${SKIP_TARGETS[@]}"; do
    if [[ "$target" == "$prefix"* ]]; then
      return 0
    fi
  done
  return 1
}

# Collect mounted Btrfs target paths and current options
while IFS=$'\t' read -r target opts; do
  [[ -z "$target" ]] && continue
  should_skip "$target" && continue

  # Never try to remount strictly read-only volumes
  if [[ ",${opts}," == *",ro,"* ]]; then
    continue
  fi

  # Skip if already configured
  if [[ ",${opts}," == *",commit=5,"* ]] && [[ ",${opts}," == *",noatime,"* ]]; then
    continue
  fi

  echo "[btrfs-resilient] Remounting $target with $DESIRED_OPTS"
  if ! mount -o "remount,${DESIRED_OPTS}" "$target"; then
    echo "[btrfs-resilient] Warning: could not remount $target (continuing boot)" >&2
  fi
done < <(findmnt -rn -t btrfs -o TARGET,OPTIONS || true)
