#!/usr/bin/env python3
"""Swap only the recovery vendor_ramdisk fragment in vendor_boot v4 images."""
import os
import struct
import sys

MAGIC = b"VNDRBOOT"
HEADER_FMT = "<8s5I2048sI16sIIQ4I"
ENTRY_FMT = "<III32s16I"
PARTITION_SIZE = 67108864
AVB_FOOTER_SIZE = 256
AVB_FOOTER_MAGIC = b"AVBf"
RECOVERY_TYPE = 2
SLOTS = ("/dev/block/by-name/vendor_boot_a", "/dev/block/by-name/vendor_boot_b")


def pages(size, page_size):
    return (size + page_size - 1) // page_size * page_size


def log(message):
    print(f"vendor_boot_swap: {message}", flush=True)
    try:
        with open("/dev/kmsg", "w") as kmsg:
            kmsg.write(f"vendor_boot_swap: {message}\n")
    except OSError:
        pass


def parse(data):
    if len(data) < struct.calcsize(HEADER_FMT) or data[:8] != MAGIC:
        raise ValueError("vendor_boot magic or header missing")
    fields = struct.unpack_from(HEADER_FMT, data, 0)
    header = {
        "magic": fields[0],
        "version": fields[1],
        "page_size": fields[2],
        "kernel_load_address": fields[3],
        "ramdisk_load_address": fields[4],
        "vendor_ramdisk_size": fields[5],
        "cmdline": fields[6],
        "tags_load_address": fields[7],
        "product_name": fields[8],
        "header_size": fields[9],
        "dtb_size": fields[10],
        "dtb_load_address": fields[11],
        "table_size": fields[12],
        "entry_num": fields[13],
        "entry_size": fields[14],
        "bootconfig_size": fields[15],
    }
    if header["version"] != 4:
        raise ValueError(f"unsupported vendor_boot version {header['version']}")
    if header["entry_size"] != struct.calcsize(ENTRY_FMT):
        raise ValueError(f"unsupported table entry size {header['entry_size']}")
    page_size = header["page_size"]
    ramdisk_base = pages(header["header_size"], page_size)
    dtb_offset = ramdisk_base + pages(header["vendor_ramdisk_size"], page_size)
    table_offset = dtb_offset + pages(header["dtb_size"], page_size)
    bootconfig_offset = table_offset + pages(header["table_size"], page_size)

    entries = []
    for idx in range(header["entry_num"]):
        start = table_offset + idx * header["entry_size"]
        raw = struct.unpack_from(ENTRY_FMT, data, start)
        entries.append({
            "size": raw[0],
            "offset": raw[1],
            "type": raw[2],
            "name": raw[3],
            "board_id": raw[4:],
            "data": data[ramdisk_base + raw[1]:ramdisk_base + raw[1] + raw[0]],
        })

    dtb = data[dtb_offset:dtb_offset + header["dtb_size"]]
    bootconfig = data[bootconfig_offset:bootconfig_offset + header["bootconfig_size"]]
    return header, entries, dtb, bootconfig


def avb_image_size(data):
    footer_pos = len(data) - AVB_FOOTER_SIZE
    if footer_pos >= 0 and data[footer_pos:footer_pos + 4] == AVB_FOOTER_MAGIC:
        return struct.unpack_from("<Q", data, footer_pos + 12)[0]
    return len(data)


def build(header, entries, dtb, bootconfig, tail=b""):
    page_size = header["page_size"]
    header_size = pages(header["header_size"], page_size)
    ramdisk = bytearray()
    total = 0
    for entry in entries:
        entry["offset"] = total
        entry["size"] = len(entry["data"])
        ramdisk.extend(entry["data"])
        total += len(entry["data"])

    out = bytearray(PARTITION_SIZE)
    header["vendor_ramdisk_size"] = total
    header["table_size"] = header["entry_num"] * header["entry_size"]
    packed_header = struct.pack(HEADER_FMT, *(
        header[k] for k in (
            "magic", "version", "page_size", "kernel_load_address",
            "ramdisk_load_address", "vendor_ramdisk_size", "cmdline",
            "tags_load_address", "product_name", "header_size", "dtb_size",
            "dtb_load_address", "table_size", "entry_num", "entry_size",
            "bootconfig_size",
        )
    ))
    out[:len(packed_header)] = packed_header
    pos = header_size
    for chunk in (ramdisk, dtb):
        out[pos:pos + len(chunk)] = chunk
        pos += pages(len(chunk), page_size)
    for idx, entry in enumerate(entries):
        packed = struct.pack(ENTRY_FMT, entry["size"], entry["offset"],
                             entry["type"], entry["name"], *entry["board_id"])
        out[pos + idx * header["entry_size"]:pos + idx * header["entry_size"] + len(packed)] = packed
    pos += pages(header["table_size"], page_size)
    out[pos:pos + len(bootconfig)] = bootconfig
    if tail:
        tail_offset = len(out) - len(tail)
        if pos > tail_offset:
            raise ValueError("patched vendor_boot exceeds available space")
        out[tail_offset:] = tail
    return out


def extract_recovery(image_path, out_path):
    with open(image_path, "rb") as image:
        data = image.read(PARTITION_SIZE)
    _, entries, _, _ = parse(data)
    matches = [e for e in entries if e["type"] == RECOVERY_TYPE or e["name"].rstrip(b"\0") == b"recovery"]
    if not matches:
        raise ValueError("no recovery vendor_ramdisk fragment found")
    with open(out_path, "wb") as out:
        out.write(matches[0]["data"])
    log(f"extracted {len(matches[0]['data'])} bytes from {image_path}")


def swap_fragment(data, recovery_fragment):
    header, entries, dtb, bootconfig = parse(data)
    matches = [i for i, e in enumerate(entries)
               if e["type"] == RECOVERY_TYPE or e["name"].rstrip(b"\0") == b"recovery"]
    if not matches:
        raise ValueError("no recovery vendor_ramdisk fragment found")
    idx = matches[0]
    old_name = entries[idx]["name"].rstrip(b"\0").decode("ascii", "replace")
    old_size = entries[idx]["size"]
    entries[idx]["data"] = recovery_fragment
    image_size = min(avb_image_size(data), PARTITION_SIZE)
    tail = data[image_size:PARTITION_SIZE]
    return build(header, entries, dtb, bootconfig, tail), old_name, old_size


def patch_slot(slot, recovery_fragment):
    if not os.path.exists(slot):
        log(f"skipping absent {slot}")
        return
    with open(slot, "rb") as device:
        data = device.read(PARTITION_SIZE)
    out, old_name, old_size = swap_fragment(data, recovery_fragment)
    with open(slot, "r+b") as device:
        device.write(out)
        device.flush()
        os.fsync(device.fileno())
    log(f"patched {slot}: {old_name} {old_size} -> {len(recovery_fragment)} bytes")


def patch_image(src_path, recovery_fragment, out_path):
    with open(src_path, "rb") as src:
        data = src.read(PARTITION_SIZE)
    out, old_name, old_size = swap_fragment(data, recovery_fragment)
    with open(out_path, "wb") as dst:
        dst.write(out)
    log(f"patched {src_path} -> {out_path}: {old_name} {old_size} -> {len(recovery_fragment)} bytes")


def main():
    if len(sys.argv) == 4 and sys.argv[1] == "--extract":
        extract_recovery(sys.argv[2], sys.argv[3])
        return
    if len(sys.argv) == 5 and sys.argv[1] == "--patch":
        with open(sys.argv[3], "rb") as fragment:
            recovery_fragment = fragment.read()
        patch_image(sys.argv[2], recovery_fragment, sys.argv[4])
        return
    if len(sys.argv) != 2:
        raise SystemExit("usage: vendor_boot_swap.py [--extract img out | --patch src recovery_fragment out] [recovery_fragment]")
    with open(sys.argv[1], "rb") as fragment:
        recovery_fragment = fragment.read()
    for slot in SLOTS:
        patch_slot(slot, recovery_fragment)


if __name__ == "__main__":
    main()
