#!/system/bin/sh
# update_engine_sideload rejects SPL downgrades when ro.boot.verifiedbootstate=green.
# This device spoofs lock state in software. Set props to unlocked/orange for OTA installs.
# In-memory only. No persist or partition writes.

log() { echo "galaga_vbmeta_spoof: $*" > /dev/kmsg; }

setp() {
    name=$1
    value=$2
    if command -v resetprop >/dev/null 2>&1; then
        resetprop "$name" "$value" 2>/dev/null || true
    fi
    # resetprop handles boot-image ro.* props. setprop is the fallback.
    setprop "$name" "$value" 2>/dev/null || true
}

setp ro.boot.verifiedbootstate orange
setp ro.boot.vbmeta.device_state unlocked
setp ro.boot.flash.locked 0
setp ro.boot.veritymode enforcing
setp ro.boot.vbmeta.invalidate_on_error no

log "verifiedbootstate=$(getprop ro.boot.verifiedbootstate) device_state=$(getprop ro.boot.vbmeta.device_state) flash.locked=$(getprop ro.boot.flash.locked)"