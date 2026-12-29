#!/bin/bash
# Repack TWRP into the galaga vendor_boot two-fragment layout.
# Fragment 0: stock platform minus stock recovery userspace.
# Fragment 1: TWRP recovery root.
# Usage: repack-stock-vendor-boot.sh [--permissive|--enforcing]
set -euo pipefail

permissive=0
for arg in "$@"; do
    case $arg in
        --permissive) permissive=1 ;;
        --enforcing) permissive=0 ;;
        *) echo "unknown arg $arg" >&2; exit 2 ;;
    esac
done

if [ -n "${ANDROID_BUILD_TOP:-}" ]; then
    top=$ANDROID_BUILD_TOP
else
    script_dir=$(cd "$(dirname "$0")" && pwd)
    if [ -d "$script_dir/../../../../out" ] || [ -d "$script_dir/../../../../build" ]; then
        top=$(cd "$script_dir/../../../.." && pwd)
    else
        top=$(cd "$script_dir/../../.." && pwd)
    fi
fi
device=$top/device/nothing/galaga
product=$top/out/target/product/galaga
work=$product/galaga-repack
rm -rf "$work"; mkdir -p "$work"

mkbootimg="python3 $top/system/tools/mkbootimg/mkbootimg.py"
avbtool="python3 $top/external/avb/avbtool.py"

twrp_frag=$product/obj/PACKAGING/vendor_ramdisk_fragments_intermediates/recovery.cpio.lz4
if [ -f "$twrp_frag" ]; then
    lz4 -dc "$twrp_frag" > "$work/twrp.cpio"
else
    test -d "$product/recovery/root"
    "$top/out/host/linux-x86/bin/mkbootfs" "$product/recovery/root" > "$work/twrp.cpio"
fi
# Recovery fragment omits libsysutils needed by recovery/libtar.
sysutils=$product/system/lib64/libsysutils.so
test -f "$sysutils"
mkdir -p "$work/twrp-extra/system/lib64"
cp "$sysutils" "$work/twrp-extra/system/lib64/libsysutils.so"
# API 36 HIDL memory libs need __libcpp_verbose_abort missing from recovery libc++.
libcxx_v36=$top/vendor/recovery/prebuilt/arm64/libc++_v36.so
test -f "$libcxx_v36"
cp "$libcxx_v36" "$work/twrp-extra/system/lib64/libc++.so"
# Real /vendor shadows recovery/root/vendor, so place HIDL memory libs in system/lib64.
hidl_src=$device/recovery/root/vendor/lib64
for lib in libhidlmemory.so 'android.hidl.memory@1.0.so' 'android.hidl.memory.token@1.0.so'; do
    test -f "$hidl_src/$lib"
    cp "$hidl_src/$lib" "$work/twrp-extra/system/lib64/$lib"
done
( cd "$work/twrp-extra" && find system -print | cpio -o -H newc --owner=0:0 ) \
    > "$work/twrp-extra.cpio" 2>/dev/null
cat "$work/twrp.cpio" "$work/twrp-extra.cpio" > "$work/twrp-merged.cpio"
mv "$work/twrp-merged.cpio" "$work/twrp.cpio"
echo "injected libsysutils.so, API 36 libc++.so and HIDL memory libs into the recovery fragment"
# Soong installs recovery vintf_fragments into system/etc/vintf/manifest/, which
# servicemanager rejects as a device manifest in the framework directory.
# Move the AIDL health fragment to vendor/etc/vintf/manifest/ in place so all
# other entry metadata stays intact.
python3 - "$work/twrp.cpio" <<'PY'
import sys

path = sys.argv[1]
src = b"system/etc/vintf/manifest/android.hardware.health-service.example.xml"
dst = b"vendor/etc/vintf/manifest/android.hardware.health-service.example.xml"
data = open(path, "rb").read()
out = bytearray()
deferred = bytearray()
pos = 0
moved = 0

while pos < len(data):
    if data[pos:pos + 6] == b"\x00" * 6:
        out.extend(data[pos:])
        break
    magic = data[pos:pos + 6]
    if magic not in (b"070701", b"070702"):
        raise SystemExit(f"unexpected cpio magic {magic!r} at offset {pos}")
    hdr = data[pos:pos + 110]
    filesize = int(hdr[54:62], 16)
    namesize = int(hdr[94:102], 16)
    name_start = pos + 110
    name_raw = data[name_start:name_start + namesize]
    name_pad = (4 - ((110 + namesize) % 4)) % 4
    data_start = name_start + namesize + name_pad
    data_pad = (4 - (filesize % 4)) % 4
    payload = data[data_start:data_start + filesize]
    name = name_raw[:-1]

    if name == b"TRAILER!!!" and deferred:
        out.extend(deferred)
        deferred.clear()

    renamed = False
    if name == src:
        name = dst
        moved += 1
        renamed = True
    elif name == b"./" + src:
        name = b"./" + dst
        moved += 1
        renamed = True

    new_name_raw = name + b"\x00"
    new_namesize = len(new_name_raw)
    new_name_pad = (4 - ((110 + new_namesize) % 4)) % 4
    new_hdr = (hdr[:94] + f"{new_namesize:08X}".encode("ascii") + hdr[102:110]) if renamed else hdr
    target = deferred if renamed else out
    target.extend(new_hdr)
    target.extend(new_name_raw)
    target.extend(b"\x00" * new_name_pad)
    target.extend(payload)
    target.extend(b"\x00" * data_pad)
    pos = data_start + filesize + data_pad

    if name == b"TRAILER!!!":
        while pos < len(data) and data[pos:pos + 1] == b"\x00":
            out.append(0)
            pos += 1

if deferred:
    out.extend(deferred)

if moved:
    with open(path, "wb") as f:
        f.write(out)
    print(f"moved {moved} health vintf fragment(s) to {dst.decode()}")
else:
    print(f"note: {src.decode()} not present in recovery fragment")
PY
# Kernel initramfs unpacker requires legacy lz4 frames.
lz4 -l -12 --favor-decSpeed -f "$work/twrp.cpio" "$work/twrp.lz4" >/dev/null

platform=$device/prebuilt/stock_vendor_ramdisk00.cpio.lz4
test -f "$platform"

# Drop stock recovery userspace; keep normal-boot files.
platform_cpio=$work/platform.cpio
platform_root=$work/platform-root
lz4 -dc "$platform" > "$platform_cpio"

rm -rf "$platform_root"
mkdir -p "$platform_root"
( cd "$platform_root" && cpio -idm --quiet < "$platform_cpio" )
for tree in system res; do
    if [ -e "$platform_root/$tree" ]; then
        echo "removing stock recovery tree '$tree' from platform fragment"
        rm -rf "${platform_root:?}/$tree"
    fi
done
platform_trimmed=$work/platform-trimmed.cpio
( cd "$platform_root" && find . -mindepth 1 -printf '%P\0' \
    | cpio -o -H newc --null --owner=0:0 2>/dev/null ) > "$platform_trimmed"

stock_modules=$work/stock-modules.txt
cpio -it < "$platform_trimmed" 2>/dev/null | sed -n 's#^lib/modules/##p' | sort > "$stock_modules"
echo "=== stock vendor_boot lib/modules ($(wc -l < "$stock_modules") files) ==="
cat "$stock_modules"

recovery_modules=$device/recovery/root/vendor/lib/modules/modules.load.recovery
missing=()
if [ -f "$recovery_modules" ]; then
    while read -r m; do
        case $m in *.ko) ;; *) continue ;; esac
        grep -qx "$m" "$stock_modules" || missing+=("$m")
    done < "$recovery_modules"
else
    echo "WARNING: $recovery_modules missing; cannot check recovery modules" >&2
fi

echo "=== recovery modules NOT in stock fragment (${#missing[@]}) ==="
platform_merged=$work/platform-merged.cpio
cp "$platform_trimmed" "$platform_merged"
if [ "${#missing[@]}" -gt 0 ]; then
    printf '%s\n' "${missing[@]}"
    src_modules=$product/vendor_ramdisk/lib/modules
    if [ ! -d "$src_modules" ]; then
        src_modules=$device/prebuilt/modules/vendor_boot
    fi
    mkdir -p "$work/platform-extra/lib/modules"
    added=0
    for m in "${missing[@]}"; do
        if [ -f "$src_modules/$m" ]; then
            cp "$src_modules/$m" "$work/platform-extra/lib/modules/$m"
            added=$((added + 1))
        else
            echo "WARNING: no source for $m" >&2
        fi
    done
    if [ "$added" -gt 0 ]; then
        # Build depmod indexes only BOARD_VENDOR_RAMDISK_KERNEL_MODULES
        # Overlaying its database hides every stock module from modprobe
        # Regenerate over the merged set with the build/make staging layout
        depmod_root=$work/depmod
        rm -rf "$depmod_root"
        mkdir -p "$depmod_root/lib/modules/0.0/lib/modules"
        cp "$platform_root"/lib/modules/*.ko "$depmod_root/lib/modules/0.0/lib/modules/"
        cp "$work"/platform-extra/lib/modules/*.ko "$depmod_root/lib/modules/0.0/lib/modules/"
        depmod_bin=$top/out/host/linux-x86/bin/depmod
        if [ ! -x "$depmod_bin" ]; then
            depmod_bin=$(command -v depmod)
        fi
        test -x "$depmod_bin"
        LD_LIBRARY_PATH=$top/out/host/linux-x86/lib64${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH} \
            "$depmod_bin" -b "$depmod_root" 0.0
        # build/make rewrites the versioned relative paths to /lib/modules/...
        sed -i.tmp -e 's|\([^: ]*lib/modules/[^: ]*\)|/\1|g' \
            "$depmod_root/lib/modules/0.0/modules.dep"
        for meta in modules.dep modules.alias modules.softdep; do
            cp "$depmod_root/lib/modules/0.0/$meta" "$work/platform-extra/lib/modules/$meta"
        done
        # Recovery init reads /lib/modules/modules.load.recovery and skips modules not listed there.
        # Keep the stock recovery set because it includes recovery-only modules.
        # Append only the device-specific modules in load order.
        # The four charger modules are bootinfo dependencies and are listed explicitly.
        # Keep Trustonic modules out of first-stage loading, same as stock recovery.
        recovery_load=$work/platform-extra/lib/modules/modules.load.recovery
        cp "$platform_root/lib/modules/modules.load.recovery" "$recovery_load"
        for m in nu2115_charger.ko sc8541_charger.ko sgm41606S_charger.ko \
                 upm6720_charger.ko touchpanel_event_notify.ko bootinfo.ko ft3683g.ko; do
            grep -qx "$m" "$recovery_load" || echo "$m" >> "$recovery_load"
        done
        ( cd "$work/platform-extra" && find lib -print | cpio -o -H newc --owner=0:0 ) \
            > "$work/platform-extra.cpio" 2>/dev/null
        cat "$platform_trimmed" "$work/platform-extra.cpio" > "$platform_merged"
        echo "merged $added module(s), depmod metadata and the recovery load list into the platform fragment"
    fi
fi

platform_frag=$work/platform.lz4
lz4 -l -12 --favor-decSpeed -f "$platform_merged" "$platform_frag" >/dev/null
echo "=== platform fragment: $(wc -c < "$platform_frag") bytes ==="

vendor_cmdline='bootopt=64S3,32N2,64N2 log_buf_len=1M ignore_loglevel printk.devkmsg=on'
if [ "$permissive" = 1 ]; then
    vendor_cmdline="$vendor_cmdline androidboot.selinux=permissive"
fi

$mkbootimg \
    --header_version 4 \
    --pagesize 0x00001000 \
    --base 0x3FFF8000 \
    --kernel_offset 0x00008000 \
    --ramdisk_offset 0x26F08000 \
    --tags_offset 0x07C88000 \
    --dtb_offset 0x07C88000 \
    --vendor_cmdline "$vendor_cmdline" \
    --board '' \
    --dtb "$device/prebuilt/dtb/mt6878.dtb" \
    --ramdisk_type 1 --ramdisk_name '' --vendor_ramdisk_fragment "$platform_frag" \
    --ramdisk_type 2 --ramdisk_name recovery --vendor_ramdisk_fragment "$work/twrp.lz4" \
    --vendor_boot "$work/vendor_boot-unsigned.img"

output=$product/vendor_boot-ofox-galaga.img
cp "$work/vendor_boot-unsigned.img" "$output"

# Zero-salt test AVB footer for unlocked bootloader use.
$avbtool add_hash_footer \
    --image "$output" \
    --partition_name vendor_boot \
    --partition_size 67108864 \
    --hash_algorithm sha256 \
    --salt 0000000000000000000000000000000000000000000000000000000000000000 \
    --internal_release_string 'avbtool 1.2.0'

zip=$(ls -1t "$product"/OrangeFox*.zip 2>/dev/null | head -n 1 || true)
if [ -n "$zip" ]; then
    zipwork=$work/zip
    rm -rf "$zipwork"
    mkdir -p "$zipwork"
    unzip -q "$zip" -d "$zipwork"
    update_binary=$zipwork/META-INF/com/google/android/update-binary
    if [ ! -f "$update_binary" ] || ! grep -qE '^FOX_INSTALLER_VENDOR_BOOT_RAMDISK_INSTALL="?1"?$' "$update_binary"; then
        echo "ERROR: $(basename "$zip") does not have FOX_INSTALLER_VENDOR_BOOT_RAMDISK_INSTALL enabled" >&2
        exit 1
    fi
    if [ ! -f "$zipwork/magiskboot" ]; then
        echo "ERROR: $(basename "$zip") is missing magiskboot for ramdisk-only install" >&2
        exit 1
    fi
    ramdisk_entries=()
    if [ -f "$zipwork/recovery.img" ]; then
        cp -f "$output" "$zipwork/recovery.img"
        echo "patched recovery.img in $(basename "$zip")"
    fi
    for entry in vendor_ramdisk_recovery.cpio vendor_ramdisk/recovery.cpio; do
        if [ -f "$zipwork/$entry" ]; then
            cp -f "$work/twrp.lz4" "$zipwork/$entry"
            echo "patched $entry in $(basename "$zip")"
            ramdisk_entries+=("$entry")
        fi
    done
    if [ "${#ramdisk_entries[@]}" -eq 0 ]; then
        echo "ERROR: $(basename "$zip") is missing recovery ramdisk fragment for ramdisk-only install" >&2
        exit 1
    fi
    # The zip must carry the repacked image and ramdisk fragment
    # Flashing the plain-build recovery.img or ramdisk does not boot
    if [ -f "$zipwork/recovery.img" ] && ! cmp -s "$output" "$zipwork/recovery.img"; then
        echo "ERROR: recovery.img in $(basename "$zip") is not the repacked image" >&2
        exit 1
    fi
    for entry in "${ramdisk_entries[@]}"; do
        if ! cmp -s "$work/twrp.lz4" "$zipwork/$entry"; then
            echo "ERROR: $entry in $(basename "$zip") is not the repacked ramdisk" >&2
            exit 1
        fi
    done
    find "$zipwork/META-INF" -type f -name 'update-binary' -exec chmod 755 {} + 2>/dev/null || true
    rm -f "$zipwork/META-INF/"*.RSA "$zipwork/META-INF/"*.DSA "$zipwork/META-INF/"*.EC \
        "$zipwork/META-INF/"*.SF "$zipwork/META-INF/MANIFEST.MF"
    # Rebuild the zip so both the file and the extracted tree carry the repacked image
    test -n "$(command -v zip)"
    zip_unsigned="$work/unsigned.zip"
    rm -f "$zip" "$zip_unsigned"
    ( cd "$zipwork" && zip -qr9 "$zip_unsigned" . )
    # Re-sign with OrangeFox's zipsigner-3.0.jar (same key/format as OrangeFox_A16.sh).
    zipsigner=$top/vendor/recovery/signature/zipsigner-3.0.jar
    test -f "$zipsigner"
    java_bin=$(command -v java)
    test -n "$java_bin"
    "$java_bin" -jar "$zipsigner" "$zip_unsigned" "$zip"
    rm -f "$zip_unsigned"
    zip_entries=$(unzip -Z1 "$zip")
    grep -qx 'META-INF/MANIFEST.MF' <<< "$zip_entries" || {
        echo "ERROR: signed $(basename "$zip") is missing META-INF/MANIFEST.MF" >&2
        exit 1
    }
    grep -qE '^META-INF/.*\.SF$' <<< "$zip_entries" || {
        echo "ERROR: signed $(basename "$zip") is missing signature file (.SF)" >&2
        exit 1
    }
    grep -qE '^META-INF/.*\.(RSA|DSA|EC)$' <<< "$zip_entries" || {
        echo "ERROR: signed $(basename "$zip") is missing signature block (.RSA/.DSA/.EC)" >&2
        exit 1
    }
    if [ -f "$zipwork/recovery.img" ] && ! unzip -p "$zip" recovery.img | cmp -s "$output" -; then
        echo "ERROR: recovery.img in signed $(basename "$zip") does not match $output" >&2
        exit 1
    fi
    for entry in "${ramdisk_entries[@]}"; do
        if ! unzip -p "$zip" "$entry" | cmp -s "$work/twrp.lz4" -; then
            echo "ERROR: $entry in signed $(basename "$zip") does not match $work/twrp.lz4" >&2
            exit 1
        fi
    done
    if [ -f "$zip.md5" ]; then
        ( cd "$(dirname "$zip")" && md5sum "$(basename "$zip")" > "$(basename "$zip").md5" )
    fi
    echo "rebuilt and signed $(basename "$zip") with the repacked recovery image and ramdisk"
fi

ls -l "$output"
sha256sum "$output"
