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

Download the latest image from [Releases](https://github.com/RipperHybrid/android_recovery_galaga/releases).

The bootloader must be unlocked. Galaga has no recovery partition, so flash the release `.img` directly to `vendor_boot`.

```bash
adb reboot bootloader
fastboot flash vendor_boot TWRP-14.1-Unofficial-Galaga-*.img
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
