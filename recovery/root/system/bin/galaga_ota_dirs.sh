#!/system/bin/sh
# Prepare /metadata and /data directories required by libsnapshot and libfiemap
# for Virtual A/B sideload in recovery. Never formats or wipes anything.

TAG="galaga_ota_dirs"

log_msg() {
    echo "$TAG: $*" > /dev/kmsg 2>/dev/null || true
}

mounted() {
    grep -q " $1 " /proc/mounts 2>/dev/null
}

# /metadata: AOSP init.rc post-fs dirs (ota, ota/snapshots) and gsid.rc dirs (gsi/ota).
mkdir -p /metadata 2>/dev/null
if ! mounted /metadata; then
    mount -t f2fs -o rw,noatime,nosuid,nodev,discard,sync /dev/block/by-name/metadata /metadata 2>/dev/null || \
        mount -t f2fs -o rw,noatime,nosuid,nodev,discard,sync /dev/block/bootdevice/by-name/metadata /metadata 2>/dev/null || true
fi

if mounted /metadata; then
    mkdir -p /metadata/ota /metadata/ota/snapshots
    chown 0:1000 /metadata/ota /metadata/ota/snapshots 2>/dev/null || true
    chmod 0750 /metadata/ota /metadata/ota/snapshots

    mkdir -p /metadata/gsi /metadata/gsi/ota
    chown 0:1000 /metadata/gsi /metadata/gsi/ota 2>/dev/null || true
    chmod 0771 /metadata/gsi /metadata/gsi/ota

    mkdir -p /metadata/vold
    chown 0:0 /metadata/vold 2>/dev/null || true
    chmod 0700 /metadata/vold

    mkdir -p /metadata/apex /metadata/apex/sessions
    chown 0:1000 /metadata/apex /metadata/apex/sessions 2>/dev/null || true
    chmod 0700 /metadata/apex /metadata/apex/sessions

    restorecon -R /metadata/ota /metadata/gsi >/dev/null 2>&1 || true
    sync
    log_msg "/metadata ready"
else
    log_msg "WARNING: /metadata not mounted; skipped metadata dirs"
fi

# /data: libfiemap ImageManager stores COW image files in /data/gsi/ota.
# Only use an existing TWRP mount; mounting raw userdata here bypasses FBE v2 metadata encryption.
if mounted /data; then
    mkdir -p /data/gsi/ota
    chown 0:0 /data/gsi /data/gsi/ota 2>/dev/null || true
    chmod 0700 /data/gsi /data/gsi/ota
    restorecon /data/gsi /data/gsi/ota >/dev/null 2>&1 || true
    sync
    log_msg "/data/gsi/ota ready"
else
    log_msg "WARNING: /data not mounted; skipped /data/gsi/ota"
fi

exit 0
