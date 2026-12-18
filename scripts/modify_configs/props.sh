#!/bin/bash
set -euo pipefail

if [ "$#" -ne 1 ]; then
    echo "[❌] Incorrect arguments!"
    echo "     Using: $0 <BASE_DIR>"
    exit 1
fi

BASE_DIR=$1
BUILD_PROP="${BASE_DIR}/system_a/system/build.prop"

ADD_PROP_LIST=(
    "persist.camera.HAL3.enabled=1"
    "persist.camera.privapp.list=org.codeaurora.snapcam"
    "media.camera.ts.monotonic=1"
    "persist.camera.gyro.android=4"
    "persist.camera.eis.enable=1"
    "persist.camera.is_type=4"
    "ro.surface_flinger.use_content_detection_for_refresh_rate=false"
    "ro.surface_flinger.set_frame_rate_multiple_threshold=0"
    "ro.surface_flinger.enable_frame_rate_override=true"
)

append_prop() {
    if ! sudo grep -q "^${1%%=*}=" "$BUILD_PROP"; then
        echo "[+] Adding prop '${1}'"
        sudo sed -i "$ a ${1}" "$BUILD_PROP"
    else
        echo "[i] Prop '${1%%=*}' already present, skipping"
    fi
}

for prop in "${ADD_PROP_LIST[@]}"; do
    append_prop "$prop"
done

sudo chown 0:0 "$BUILD_PROP"
sudo chmod 0644 "$BUILD_PROP"
sudo setfattr -n security.selinux -v u:object_r:system_file:s0 "$BUILD_PROP"
