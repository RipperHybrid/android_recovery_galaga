#!/system/bin/sh
# File-backed COW images on /data need dm-linear over raw userdata.
# f2fs holds an exclusive claim on userdata while /data is mounted.
# DM_TABLE_LOAD then fails with Device or resource busy.
# Removing /metadata/ota forces update_engine non-snapshot overwrite.
# This script never formats, wipes, or mounts /data.

TAG="pre_rom_flash"

log_msg() {
    echo "$TAG: $*" > /dev/kmsg 2>/dev/null || true
}

mounted() {
    grep -q " /metadata " /proc/mounts 2>/dev/null
}

if ! mounted /metadata; then
    mkdir -p /metadata 2>/dev/null
    mount -t f2fs -o rw,noatime,nosuid,nodev,discard,sync /dev/block/by-name/metadata /metadata 2>/dev/null || \
        mount -t f2fs -o rw,noatime,nosuid,nodev,discard,sync /dev/block/bootdevice/by-name/metadata /metadata 2>/dev/null || true
fi

if mounted /metadata; then
    rm -rf /metadata/ota
    sync
    umount /metadata 2>/dev/null || true
    log_msg "removed /metadata/ota; unmounted /metadata (non-snapshot OTA overwrite)"
else
    log_msg "WARNING: could not mount /metadata; clearing rootfs /metadata/ota only"
fi

# init.rc may create /metadata/ota in the rootfs while /metadata is unmounted.
rm -rf /metadata/ota 2>/dev/null || true

exit 0
