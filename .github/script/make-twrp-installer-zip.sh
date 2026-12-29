#!/bin/bash
# Build a flashable zip that swaps only the recovery ramdisk in vendor_boot.
# Usage: make-twrp-installer-zip.sh <vendor_boot.img> <output.zip>
set -euo pipefail

img=$1
zip=$2
test -f "$img"

mkdir -p "$(dirname "$zip")"
zip="$(cd "$(dirname "$zip")" && pwd)/$(basename "$zip")"

script_dir=$(cd "$(dirname "$0")" && pwd)
device=$script_dir/../..
work=$(dirname "$img")/galaga-installer
rm -rf "$work"
mkdir -p "$work/zip/META-INF/com/google/android" "$work/zip/installer"

python3 "$device/installer/vendor_boot_swap.py" --extract "$img" "$work/zip/installer/recovery.cpio.lz4"
cp "$device/installer/vendor_boot_swap.py" "$work/zip/installer/vendor_boot_swap.py"
cp "$device/installer/update-binary" "$work/zip/META-INF/com/google/android/update-binary"
cp "$device/installer/updater-script" "$work/zip/META-INF/com/google/android/updater-script"
chmod 755 "$work/zip/META-INF/com/google/android/update-binary"

rm -f "$zip"
( cd "$work/zip" && zip -r -9 "$zip" META-INF installer )
ls -l "$zip"
