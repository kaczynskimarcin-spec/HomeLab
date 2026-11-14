#!/usr/bin/env bash
set -Eeuo pipefail
umask 077

# Store real system inventory outside the Git working tree by default.
# Override with HOMELAB_INVENTORY_OUTPUT if needed.
OUTPUT="${HOMELAB_INVENTORY_OUTPUT:-$HOME/.local/state/homelab/inventory/system.txt}"

mkdir -p "$(dirname "$OUTPUT")"

{
    echo "=== HOMELAB SYSTEM INVENTORY ==="
    echo "Generated: $(date)"
    echo

    echo "=== SYSTEM ==="
    hostnamectl

    echo
    echo "=== KERNEL ==="
    uname -r

    echo
    echo "=== CPU ==="
    lscpu | grep -E 'Model name|CPU\(s\):'

    echo
    echo "=== MEMORY ==="
    free -h

    echo
    echo "=== STORAGE ==="
    lsblk -o NAME,SIZE,FSTYPE,MOUNTPOINTS

    echo
    echo "=== NETWORK ==="
    ip -br addr

    echo
    echo "=== ROUTES ==="
    ip route
} > "$OUTPUT"

chmod 600 "$OUTPUT"
echo "Inventory saved locally to: $OUTPUT"
