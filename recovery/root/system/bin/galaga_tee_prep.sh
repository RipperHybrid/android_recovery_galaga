#!/system/bin/sh
# Prepare Trustonic mcRegistry for mcDriverDaemon in recovery.
# Mount persist read-only and copy mcRegistry (Store_1.tf, failure_records.dat) to tmpfs.
# Bind-mount the tmpfs copy at the stock path expected by the daemon.
# Never write persist and never reformat the SFS.

SRC=/mnt/vendor/persist/mcRegistry
mkdir -p /mnt/vendor/persist /tmp/mcRegistry /persist

# Mount persist read-only to read the existing registry.
mount -t ext4 -o ro,nosuid,nodev,noatime /dev/block/by-name/persist /mnt/vendor/persist 2>/dev/null ||
mount -t f2fs -o ro,nosuid,nodev,noatime /dev/block/by-name/persist /mnt/vendor/persist 2>/dev/null

mountpoint -q /persist || mount -o bind /mnt/vendor/persist /persist 2>/dev/null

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
