#!/system/bin/sh
# Prepare the Trustonic registry for mcDriverDaemon in recovery.
# persist is mounted read-only and its mcRegistry (the SFS Store_1.tf plus
# failure_records.dat) copied to tmpfs. The tmpfs copy is bind-mounted at the
# stock path so the daemon sees the path it expects. Real persist is never
# written and the SFS is never reformatted.
SRC=/mnt/vendor/persist/mcRegistry
mkdir -p /mnt/vendor/persist /tmp/mcRegistry

mount -t ext4 -o ro,nosuid,nodev,noatime /dev/block/by-name/persist /mnt/vendor/persist 2>/dev/null ||
mount -t f2fs -o ro,nosuid,nodev,noatime /dev/block/by-name/persist /mnt/vendor/persist 2>/dev/null

if [ -d "$SRC" ]; then
    cp -R "$SRC/." /tmp/mcRegistry/ 2>/dev/null
elif [ -d /persist/mcRegistry ]; then
    cp -R /persist/mcRegistry/. /tmp/mcRegistry/ 2>/dev/null
fi

chown -R system:system /tmp/mcRegistry
chmod 0771 /tmp/mcRegistry

mkdir -p "$SRC"
if [ "$(ls /tmp/mcRegistry | wc -l)" -gt 0 ] && mount -o bind /tmp/mcRegistry "$SRC"; then
    echo "galaga_tee_prep: bound $(ls "$SRC" | wc -l) entries at $SRC" > /dev/kmsg
    setprop galaga.tee.registry_ok 1
else
    echo "galaga_tee_prep: bind failed, not starting mobicore" > /dev/kmsg
    setprop galaga.tee.registry_ok 0
fi
