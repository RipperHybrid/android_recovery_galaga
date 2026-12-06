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

## Status

Bring-up build. `/data` decryption works on device. Other items still need validation.

## Validation

### UI
- [x] Recovery boots
- [x] Display and touch work
- [x] Screen off/wake and brightness work
- [x] Battery level is displayed
- [ ] Time and date are correct
- [ ] Screenshot works
- [ ] CPU temperature is displayed

### Storage & data
- [x] Internal storage mounts
- [x] `/data` decrypts with the device lock credential
- [x] `/metadata` mounts correctly (F2FS)
- [x] Backup and restore work
- [ ] MicroSD and USB OTG storage mount
- [ ] Important partitions are listed in mount/backup
- [ ] F2FS and EXT4 volumes mount correctly

### USB & ADB
- [ ] ADB is functional
- [ ] MTP export works
- [ ] ADB sideload works
- [ ] USB keyboard/mouse works over OTG


## Flash

```bash
fastboot flash vendor_boot vendor_boot-ofox-galaga-<run>.img
fastboot reboot recovery
```

## Notes

- Keep `/metadata` on f2fs and never reformat the Trustonic SFS.
- The AVB footer is a zero-salt test footer; unlocked bootloaders warn and continue.
- Vibration is a known OrangeFox 14.1 issue.

## Credits

- OrangeFox Recovery Project and TeamWin
- Nothing for the kernel source and firmware
