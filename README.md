# OrangeFox Recovery for Nothing CMF Phone 2 Pro (Galaga)

Unofficial OrangeFox 14.1 recovery for the Nothing CMF Phone 2 Pro (`Galaga`, model `A001`, MediaTek MT6878). The device has no recovery partition, so recovery is packed into `vendor_boot` while the stock platform fragment is kept for normal boot.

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

Almost everything works (UI/touch, decrypt, backup/restore, ADB/MTP/sideload, microSD/USB OTG). More testing is still needed. Use with caution.

## ⚡ Flash

### ADB sideload (zip)

Use this when recovery is already installed and booted.

```bash
adb reboot recovery
adb sideload OrangeFox-R12.0_1-Unofficial-Galaga.zip
```

### Fastboot (img)

Use this to install or replace recovery from the bootloader. The bootloader must be unlocked.

```bash
adb reboot bootloader
fastboot flash vendor_boot OrangeFox-R12.0_1-Unofficial-Galaga.img
fastboot reboot recovery
```

## 📝 Notes

- If a ROM flash/sideload fails, run `fastboot wipe-super <super_empty.img>` from bootloader. In recovery, you can also flash `super_empty.img` to the `Super` partition (Install Image).
- Only safe slot images are exposed. Firmware and identity partitions are intentionally not listed.
- Keep `/metadata` on f2fs and never reformat the Trustonic SFS.
- Vibration is a known OrangeFox 14.1 issue.

## ❓ FAQ

**Q: Sideload/ROM flash failed, what should I check?**  
A: A dirty/incorrect `super` state can cause this. Reboot to bootloader and run `fastboot wipe-super <super_empty.img>`. In recovery, flash the ROM's `super_empty.img` to the `Super` partition (Install Image), then retry.

**Q: What should I keep handy for unbrick/recovery?**  
A: Keep the Nothing Flash Tool and a matching stock `.ntpi` firmware package for your device.

**Q: Device shows "Press Power Button To Boot" and won't boot normally?**  
A: Boot to bootloader and run `fastboot oem cdms fix`, then reboot.

**Q: How do I share a recovery log for debugging?**  
A: Pull the OrangeFox logs with ADB:

```bash
adb pull /sdcard/Fox/logs/
```

**Q: Where do I report bugs/issues?**  
A: Share the issue with logs/details to [AshBorn](https://t.me/Ripper_Hybrid).

## Credits

- OrangeFox Recovery Project and TeamWin
- Nothing for the kernel source and firmware

## 👤 Author

- [**AshBorn**](https://t.me/Ripper_Hybrid)
