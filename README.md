# TWRP Recovery for Nothing CMF Phone 2 Pro (Galaga)

![TWRP Recovery for Nothing CMF Phone 2 Pro (Galaga)](.github/resources/banner.png)

Unofficial TWRP 14.1 recovery for the Nothing CMF Phone 2 Pro (`Galaga`, model `A001`, MediaTek MT6878). The device has no recovery partition, so recovery is packed into `vendor_boot` while the stock platform fragment is kept for normal boot.

## Device specifications

| | |
|---|---|
| SoC | MediaTek Dimensity 7300 Pro (MT6878) |
| CPU | 4 x 2.5 GHz Cortex-A78 + 4 x 2.0 GHz Cortex-A55 |
| GPU | Mali-G615 MC2 |
| RAM / storage | 8 GB / 128-256 GB, microSD (hybrid SIM slot) |
| Display | 1080 x 2392, 6.77 in, 60/120 Hz |
| Battery | 5000 mAh |
| Shipped | Android 15, NothingOS 3.2 |
| Current | Android 16, NothingOS 4.1, `B4.1-261028-1604` |
| Vendor | Android 14, SDK 34 |

## 📌 Status

Experimental. Built and packed into `vendor_boot` with AIDL KeyMint 3.0 / Gatekeeper decryption support. Use with caution.

## ⚡ Flash

Download the latest files from [Releases](https://github.com/RipperHybrid/android_recovery_galaga/releases). The bootloader must be unlocked. Galaga has no recovery partition, so recovery lives in `vendor_boot` alongside the ROM's own first-stage ramdisk, modules, DTB, and `vendor_cmdline`.

Release file names changed. Update your flash commands and saved file names when upgrading:

- `TWRP-14.1-Unofficial-Galaga-installer.zip` (recommended, Stock and custom ROMs)
- `TWRP-14.1-Unofficial-Galaga-STOCK.img` (fastboot, Stock NothingOS `B4.1-261028-1604` only)

### Installer zip (Stock and custom ROMs)

Install the `-installer.zip` from TWRP or OrangeFox (Install -> Select zip). It replaces only Fragment 1 (the recovery ramdisk) in both `vendor_boot` slots and keeps your ROM's Fragment 0, DTB, and `vendor_cmdline` untouched. No sideload or fastboot is required.

The zip is unsigned and uses the recovery's `/system/bin/python3`, so flash it from TWRP or OrangeFox. LineageOS recovery rejects unsigned zips and does not ship python3.

### Fastboot on custom ROMs (PC patcher)

If you only have fastboot, the `-installer.zip` also contains the patcher. Pull your ROM's `vendor_boot` (from the ROM zip or a rooted device), then patch it on a PC:

```bash
unzip -p TWRP-14.1-Unofficial-Galaga-installer.zip installer/vendor_boot_swap.py > vendor_boot_swap.py
unzip -p TWRP-14.1-Unofficial-Galaga-installer.zip installer/recovery.cpio.lz4 > recovery.cpio.lz4
python3 vendor_boot_swap.py --patch rom_vendor_boot.img recovery.cpio.lz4 patched_vendor_boot.img

adb reboot bootloader
fastboot flash vendor_boot patched_vendor_boot.img
```

This keeps that ROM's Fragment 0, DTB, and `vendor_cmdline` and outputs a fastboot-flashable image.

### Stock fastboot image (Stock only)

The `-STOCK.img` is a full stock-based `vendor_boot` built on NothingOS `B4.1-261028-1604`. Flash it with fastboot only when running that Stock firmware:

```bash
adb reboot bootloader
fastboot flash vendor_boot TWRP-14.1-Unofficial-Galaga-STOCK.img
fastboot reboot recovery
```

Do not flash `-STOCK.img` on a custom ROM. It overwrites the ROM's Fragment 0 modules, DTB, and `vendor_cmdline`, which can break display refresh rates and normal boot. Use the installer zip instead.

## 📝 Notes

- Always keep the stock `vendor_boot.img` for your current firmware handy in case you need to revert.
- After switching ROMs or taking an OTA, reinstall the `-installer.zip` so the TWRP fragment is restored on the new slot.
- Only safe slot images are exposed. Firmware and identity partitions are intentionally not listed.
- Keep `/metadata` on f2fs. Formatting it resets encryption keys, so only do it when wiping `/data`.
- Never format `/persist`. It holds the device security keys.

## Logs

If you run into a bug or flash issue, pull the recovery logs over ADB and share them along with a short description of what happened:

```bash
adb pull /tmp/recovery.log
adb pull /sdcard/TWRP/logs/
```

- `/tmp/recovery.log` is the current recovery session log.
- `/sdcard/TWRP/logs/` holds saved logs when copied from the recovery UI.
- If no log file is available, describe the problem clearly, the steps that triggered it, and what ROM/firmware you were using.

## ❓ FAQ

**Q: Failed to decrypt `user 10`?**
A: Private Space creates a separate user (`user 10`) with its own password. If it fails to decrypt at first, just decrypt it later using your Private Space password instead of your main lock screen password.

**Q: Sideload/ROM flash failed, what should I check?**
A: Use the ROM's matching `super_empty.img` from fastboot when the ROM provides one, then retry.

**Q: What should I keep handy for unbrick/recovery?**
A: Keep the Nothing Flash Tool and a matching stock `.ntpi` firmware package for your device.

**Q: Device shows "Press Power Button To Boot" and won't boot normally?**
A: Boot to bootloader and run `fastboot oem cdms fix`, then reboot.

**Q: Where do I report bugs/issues?**
A: Share the issue with [logs](#logs) and details to [AshBorn](https://t.me/Ripper_Hybrid).

**Q: Where can I get general help for CMF Phone 2 Pro?**
A: Join the main CMF Phone 2 Pro group: [CMFPhone2_Global](https://t.me/CMFPhone2_Global).

## Credits

- TeamWin Recovery Project
- Nothing for the kernel source and firmware
- [Nothing Archive](https://github.com/spike0en/nothing_archive) for stock firmware images

## 👤 Author

- [**AshBorn**](https://t.me/Ripper_Hybrid)
