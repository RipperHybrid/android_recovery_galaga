# TWRP Recovery for Nothing CMF Phone 2 Pro (Galaga)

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

Experimental. Use with caution.

## ⚡ Flash

The bootloader must be unlocked. Galaga has no recovery partition, so flash the two-fragment `vendor_boot-twrp-galaga.img` to `vendor_boot`.

```bash
adb reboot bootloader
fastboot flash vendor_boot vendor_boot-twrp-galaga.img
fastboot reboot recovery
```

If you use a TWRP zip, unpack it and flash its `recovery.img` the same way.

## 📝 Notes

- Only safe slot images are exposed. Firmware and identity partitions are intentionally not listed.
- Keep `/metadata` on f2fs. Formatting it resets encryption keys, so only do it when wiping `/data`.
- Never format `/persist`. It holds the device security keys.

## ❓ FAQ

**Q: Sideload/ROM flash failed, what should I check?**  
A: Use the ROM's matching `super_empty.img` from fastboot when the ROM provides one, then retry.

**Q: What should I keep handy for unbrick/recovery?**  
A: Keep the Nothing Flash Tool and a matching stock `.ntpi` firmware package for your device.

**Q: Device shows "Press Power Button To Boot" and won't boot normally?**  
A: Boot to bootloader and run `fastboot oem cdms fix`, then reboot.

**Q: How do I share a recovery log for debugging?**  
A: Pull the TWRP logs with ADB:

```bash
adb pull /sdcard/TWRP/logs/
```

**Q: Where do I report bugs/issues?**  
A: Share the issue with logs/details to [AshBorn](https://t.me/Ripper_Hybrid).

## Credits

- TeamWin Recovery Project
- Nothing for the kernel source and firmware

## 👤 Author

- [**AshBorn**](https://t.me/Ripper_Hybrid)
