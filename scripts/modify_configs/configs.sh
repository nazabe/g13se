#!/bin/bash
set -euo pipefail

if [ "$#" -ne 1 ]; then
    echo "[-] Incorrect arguments!"
    echo "     Using: $0 <BASE_DIR>"
    exit 1
fi

BASE_DIR=$1
SCRIPT_DIR=$(dirname "$(realpath "${BASH_SOURCE[0]}")")

ETC_SYSTEM_PATH="${BASE_DIR}/system_a/system/etc"
ETC_SYSTEM_EXT_PATH="${BASE_DIR}/system_ext_a/etc"

EMPTY_CONFIG="${SCRIPT_DIR}/configs/empty_config.xml"
EMPTY_FILE="${SCRIPT_DIR}/configs/appmanager.conf"

set_file_attrs() {
    sudo chown 0:0 "$1"
    sudo chmod 0644 "$1"
    sudo setfattr -n security.selinux -v u:object_r:system_file:s0 "$1"
}

REMOVE_CONFIGS=(
    "${ETC_SYSTEM_PATH}/sysconfig/facebook-hiddenapi-package-allowlist.xml"
    "${ETC_SYSTEM_PATH}/sysconfig/hiddenapi-moto-ota-package-whitelist.xml"
    "${ETC_SYSTEM_PATH}/sysconfig/hiddenapi-whitelist-com.motorola.brapps.xml"
    "${ETC_SYSTEM_PATH}/enable-disable-packages/enable-disable-com.motorola.brapps.xml"
    "${ETC_SYSTEM_PATH}/default-permissions/com.motorola.ccc.ota_notif.xml"
    "${ETC_SYSTEM_PATH}/default-permissions/default-permissions-meta.xml"
    "${ETC_SYSTEM_PATH}/default-permissions/default-permissions-ironsource.xml"
    "${ETC_SYSTEM_PATH}/init/facebook-appmanager.rc"
    "${ETC_SYSTEM_EXT_PATH}/init/init.spotifyprops.rc"
)

for config in "${REMOVE_CONFIGS[@]}"; do
    echo "[-] ${config}"
    sudo rm -rf "$config"
done

echo "[=] Writing an empty config to ${ETC_SYSTEM_PATH}/sysconfig/enable-disable-preload-apps.xml"
sudo cp "$EMPTY_CONFIG" "${ETC_SYSTEM_PATH}/sysconfig/enable-disable-preload-apps.xml"
set_file_attrs "${ETC_SYSTEM_PATH}/sysconfig/enable-disable-preload-apps.xml"

echo "[=] Writing an empty config to ${ETC_SYSTEM_PATH}/appmanager.conf"
sudo cp "$EMPTY_FILE" "${ETC_SYSTEM_PATH}/appmanager.conf"
set_file_attrs "${ETC_SYSTEM_PATH}/appmanager.conf"
