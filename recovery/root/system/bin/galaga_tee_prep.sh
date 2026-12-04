#!/system/bin/sh
# Prepare the Trustonic registry for mcDriverDaemon in recovery.
# persist is mounted read-only and its mcRegistry (the SFS Store_1.tf plus
# failure_records.dat) copied to tmpfs, so the daemon can never modify the real
# persist partition. The SFS is opened as-is; it MUST NOT be reformatted or the
# keys protecting userdata are lost.
mkdir -p /mnt/vendor/persist /tmp/mcRegistry

if [ -d /persist/mcRegistry ]; then
    SRC=/persist/mcRegistry
else
    mount -t ext4 -o ro,nosuid,nodev,noatime /dev/block/by-name/persist /mnt/vendor/persist 2>/dev/null ||
    mount -t f2fs -o ro,nosuid,nodev,noatime /dev/block/by-name/persist /mnt/vendor/persist 2>/dev/null
    SRC=/mnt/vendor/persist/mcRegistry
fi

if [ -d "$SRC" ]; then
    cp -R "$SRC/." /tmp/mcRegistry/ 2>/dev/null
fi

chown -R system:system /tmp/mcRegistry
chmod 0771 /tmp/mcRegistry
echo "galaga_tee_prep: registry $(ls /tmp/mcRegistry | wc -l) entries" > /dev/kmsg
