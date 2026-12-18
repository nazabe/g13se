#!/bin/bash
set -euo pipefail

if [ "$#" -ne 1 ]; then
    echo "[❌] Incorrect arguments!"
    echo "     Using: $0 <SUPER_IMAGE>"
    exit 1
fi

SUPER_IMAGE=$1
UNPACKED_DIR="unpacked"

echo "Custom G13SE ROM Builder based on Stock"

SUPER_DIR=$(dirname "$SUPER_IMAGE")
SUPER_RAW="$SUPER_DIR/super_raw.img"

sudo umount unpacked/mnt/system_a unpacked/mnt/product_a unpacked/mnt/system_ext_a unpacked/mnt/vendor_a 2>/dev/null || true

if [ -d "$UNPACKED_DIR" ]; then
    echo "[🗑️] Removing old unpacked directory..."
    rm -rf "$UNPACKED_DIR"
fi

if [ -f "$SUPER_RAW" ]; then
    echo "[🗑️] Removing old super_raw.img..."
    rm -f "$SUPER_RAW"
fi

echo "[⚙️] Proceeding to stage 1"
./stages/stage1.sh "$SUPER_IMAGE" "$UNPACKED_DIR"
rm -f "$SUPER_RAW"

echo "[⚙️] Proceeding to stage 2"
./stages/stage2.sh "ext4" "${UNPACKED_DIR}"

lpmake \
  --device-size 8589934592 \
  --metadata-size 65536 \
  --metadata-slots 3 \
  --block-size 4096 \
  --virtual-ab \
  --group main_a:6677622784 \
  --group main_b:0 \
  --partition product_a:readonly:2818850816:main_a \
  --image product_a=unpacked/product_a.img \
  --partition system_a:readonly:2007613440:main_a \
  --image system_a=unpacked/system_a.img \
  --partition system_ext_a:readonly:898002944:main_a \
  --image system_ext_a=unpacked/system_ext_a.img \
  --partition vendor_a:readonly:953155584:main_a \
  --image vendor_a=unpacked/vendor_a.img \
  --partition product_b:readonly:0:main_b \
  --partition system_b:readonly:0:main_b \
  --partition system_ext_b:readonly:0:main_b \
  --partition vendor_b:readonly:0:main_b \
  --output unpacked/super_custom.img
