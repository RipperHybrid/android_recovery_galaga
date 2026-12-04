#!/bin/bash
# Repack TWRP into the stock Galaga vendor_boot two-fragment layout.
# Fragment 0 is the stock PLATFORM blob, so normal boot stays intact.
# Fragment 1 is the RECOVERY fragment and is replaced by the TWRP root.
# Usage: repack-stock-vendor-boot.sh [--permissive|--enforcing]
set -euo pipefail

permissive=1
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
    top=$(cd "$(dirname "$0")/../../.." && pwd)
fi
device=$top/device/nothing/Galaga
product=$top/out/target/product/Galaga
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
# The kernel's initramfs unpacker only understands legacy-frame lz4.
lz4 -l -12 --favor-decSpeed -f "$work/twrp.cpio" "$work/twrp.lz4" >/dev/null

platform=$device/prebuilt/stock_vendor_ramdisk00.cpio.lz4
test -f "$platform"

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
    --ramdisk_type 1 --ramdisk_name '' --vendor_ramdisk_fragment "$platform" \
    --ramdisk_type 2 --ramdisk_name recovery --vendor_ramdisk_fragment "$work/twrp.lz4" \
    --vendor_boot "$work/vendor_boot-unsigned.img"

output=$product/vendor_boot-twrp-Galaga.img
cp "$work/vendor_boot-unsigned.img" "$output"

# Zero-salt test AVB footer; an unlocked bootloader warns and continues.
$avbtool add_hash_footer \
    --image "$output" \
    --partition_name vendor_boot \
    --partition_size 67108864 \
    --hash_algorithm sha256 \
    --salt 0000000000000000000000000000000000000000000000000000000000000000 \
    --internal_release_string 'avbtool 1.2.0'

ls -l "$output"
sha256sum "$output"
