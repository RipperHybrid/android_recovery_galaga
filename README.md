# OrangeFox Recovery for Nothing CMF Phone 2 Pro (Galaga)

![OrangeFox Recovery for Nothing CMF Phone 2 Pro (galaga)](.github/resources/banner.png)

Unofficial OrangeFox 16.0 recovery for the Nothing CMF Phone 2 Pro (`galaga`, model `A001`, MediaTek MT6878). The device has no recovery partition, so recovery is packed into `vendor_boot` while the stock platform fragment is kept for normal boot.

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

Almost everything works (UI/touch, decrypt, backup/restore, ADB/MTP/sideload, microSD/USB OTG, flashlight, KernelSU and KernelSU Next support). Tested on November stock firmware (`B4.1-261028-1604`). See [CHANGELOG.md](CHANGELOG.md) for tested ROMs. More testing is still needed. Use with caution.

Compared to `fox_14.1`, this branch is built on the OrangeFox 16.0 (Android 16) base (API 35 / VNDK 36) and drops the `fox_14.1` sideload USB restore patch and `OF_USE_AIDL_BOOT_CONTROL` toggle.

## ⚡ Flash

Download the latest build from [Releases](https://github.com/RipperHybrid/android_recovery_galaga/releases).

### ADB sideload (zip, recommended)

Use this on both stock and custom ROMs when a recovery is already booted. The installer replaces only the recovery ramdisk inside `vendor_boot` and keeps your ROM's own kernel modules, DTB, and cmdline intact.

```bash
adb reboot recovery
adb sideload OrangeFox-Unofficial-galaga-fox_16.0.zip
```

### Fastboot (img)

Use this to install or replace recovery from the bootloader. The bootloader must be unlocked. The standalone `.img` is built on `Stock_B4.1-261028-1604` and replaces the full `vendor_boot` partition, which can cause issues (such as low-brightness screen flickering) on custom ROMs like LineageOS 24. Prefer the `.zip` above when running a custom ROM.

```bash
adb reboot bootloader
fastboot flash vendor_boot OrangeFox-Unofficial-galaga-fox_16.0.img
fastboot reboot recovery
```

## 📝 Notes

- Always keep the stock `vendor_boot.img` for your current firmware handy in case you need to revert.
- Only safe slot images are exposed. Firmware and identity partitions are intentionally not listed.
- Keep `/metadata` on f2fs. Formatting it resets encryption keys, so only do it when wiping `/data`.
- Never format `/persist`. It holds the device security keys.

## Logs

If you run into a bug or flash issue, pull the recovery logs over ADB and share them along with a short description of what happened:

```bash
adb pull /data/recovery/log.gz
adb pull /data/recovery/last_log.gz
```

- `log.gz` is the current recovery log.
- `last_log.gz` is the log from the previous boot/session.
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

- OrangeFox Recovery Project and TeamWin
- Nothing for the kernel source and firmware
- [Nothing Archive](https://github.com/spike0en/nothing_archive) for stock firmware images

## 👤 Author

- [**AshBorn**](https://t.me/Ripper_Hybrid)
