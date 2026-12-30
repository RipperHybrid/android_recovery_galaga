#!/bin/bash
# Build a signed ramdisk-only TWRP installer zip using OrangeFox's magiskboot and zipsigner.
# Usage: make-twrp-installer-zip.sh <vendor_boot.img> <output.zip> [recovery.cpio.lz4]
set -euo pipefail

img=$1
zip=$2
test -f "$img"
img="$(cd "$(dirname "$img")" && pwd)/$(basename "$img")"

twrp_lz4=${3:-${TWRP_LZ4:-$(dirname "$img")/galaga-repack/twrp.lz4}}
test -f "$twrp_lz4"
twrp_lz4="$(cd "$(dirname "$twrp_lz4")" && pwd)/$(basename "$twrp_lz4")"
lz4_magic=$(od -An -tx1 -N4 "$twrp_lz4" | tr -d ' \n')
if [ "$lz4_magic" != "02214c18" ]; then
    echo "ERROR: $twrp_lz4 is not a legacy LZ4 frame (got magic $lz4_magic, expected 02214c18)" >&2
    exit 1
fi

mkdir -p "$(dirname "$zip")"
zip="$(cd "$(dirname "$zip")" && pwd)/$(basename "$zip")"

script_dir=$(cd "$(dirname "$0")" && pwd)
device=$script_dir/../..
work=$(dirname "$img")/galaga-installer
rm -rf "$work"
mkdir -p "$work/zip/META-INF/com/google/android" "$work/tools"

validate_magiskboot() {
    local path=$1
    local elf_head
    [ -s "$path" ] || return 1
    elf_head=$(od -An -tx1 -N5 "$path" | tr -d ' \n')
    [ "$elf_head" = "7f454c4602" ] || return 1
    # e_machine at offset 18 (little-endian uint16): 00b7 = EM_AARCH64
    [ "$(od -An -tx1 -j18 -N2 "$path" | tr -d ' \n')" = "b700" ]
}

validate_jar() {
    local path=$1
    [ -s "$path" ] || return 1
    unzip -tq "$path" >/dev/null 2>&1
}

fetch_tool() {
    local name=$1
    local dest=$2
    local validator=$3
    local local_fallback=$4
    shift 4
    local url

    for url in "$@"; do
        rm -f "$dest"
        if curl -fsSL -o "$dest" "$url" && "$validator" "$dest"; then
            echo "fetched $name from $url"
            return 0
        fi
        echo "WARNING: failed fetching valid $name from $url" >&2
    done

    if [ -f "$local_fallback" ] && "$validator" "$local_fallback"; then
        cp -f "$local_fallback" "$dest"
        echo "using bundled fallback for $name ($local_fallback)"
        return 0
    fi

    echo "ERROR: could not obtain valid $name" >&2
    return 1
}

magiskboot=${MAGISKBOOT:-}
if [ -n "$magiskboot" ]; then
    validate_magiskboot "$magiskboot" || {
        echo "ERROR: $magiskboot is not a valid arm64 ELF binary" >&2
        exit 1
    }
else
    magiskboot="$work/tools/magiskboot"
    fetch_tool magiskboot "$magiskboot" validate_magiskboot "$device/installer/tools/magiskboot" \
        "https://gitlab.com/OrangeFox/vendor/recovery/-/raw/fox_14.1/prebuilt/arm64/magiskboot" \
        "https://gitlab.com/OrangeFox/vendor/recovery/-/raw/fox_16.0/prebuilt/arm64/magiskboot"
fi

zipsigner=${ZIPSIGNER:-}
if [ -n "$zipsigner" ]; then
    validate_jar "$zipsigner" || {
        echo "ERROR: $zipsigner is not a valid jar archive" >&2
        exit 1
    }
else
    zipsigner="$work/tools/zipsigner-3.0.jar"
    fetch_tool zipsigner-3.0.jar "$zipsigner" validate_jar "$device/installer/tools/zipsigner-3.0.jar" \
        "https://gitlab.com/OrangeFox/vendor/recovery/-/raw/fox_14.1/signature/zipsigner-3.0.jar" \
        "https://gitlab.com/OrangeFox/vendor/recovery/-/raw/fox_16.0/signature/zipsigner-3.0.jar"
fi

cp "$magiskboot" "$work/zip/magiskboot"
cp "$twrp_lz4" "$work/zip/vendor_ramdisk_recovery.cpio"
cp "$img" "$work/zip/recovery-stock.img"
cp "$device/installer/update-binary" "$work/zip/META-INF/com/google/android/update-binary"
cp "$device/installer/updater-script" "$work/zip/META-INF/com/google/android/updater-script"
chmod 755 "$work/zip/magiskboot" "$work/zip/META-INF/com/google/android/update-binary"
chmod 644 "$work/zip/vendor_ramdisk_recovery.cpio" "$work/zip/recovery-stock.img" "$work/zip/META-INF/com/google/android/updater-script"

java_bin=$(command -v java)
test -n "$java_bin"

zip_unsigned="$work/unsigned.zip"
rm -f "$zip" "$zip_unsigned"
( cd "$work/zip" && zip -qr9 "$zip_unsigned" . )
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
unzip -p "$zip" magiskboot | cmp -s "$magiskboot" - || {
    echo "ERROR: magiskboot in signed $(basename "$zip") does not match source" >&2
    exit 1
}
unzip -p "$zip" vendor_ramdisk_recovery.cpio | cmp -s "$twrp_lz4" - || {
    echo "ERROR: vendor_ramdisk_recovery.cpio in signed $(basename "$zip") does not match $twrp_lz4" >&2
    exit 1
}
unzip -p "$zip" recovery-stock.img | cmp -s "$img" - || {
    echo "ERROR: recovery-stock.img in signed $(basename "$zip") does not match $img" >&2
    exit 1
}

ls -lh "$zip"
sha256sum "$zip"
