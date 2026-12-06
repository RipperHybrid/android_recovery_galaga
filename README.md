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

Bring-up build, validated on device. `/data` decryption, ADB, and MTP work, and the exposed partitions list and mount correctly. Remaining items are tracked in the validation checklist below.

## Validation

### UI
- [x] Recovery boots
- [x] Display and touch work
- [x] Screen off/wake and brightness work
- [x] Battery level is displayed
- [x] Time and date are correct
- [x] Screenshot works
- [x] CPU temperature is displayed

### Storage & data
- [x] Internal storage mounts
- [x] `/data` decrypts with the device lock credential
- [x] `/metadata` mounts correctly (F2FS)
- [x] Backup and restore work
- [x] MicroSD and USB OTG storage mount
- [x] Important partitions are listed in mount/backup
- [x] F2FS and EXT4 volumes mount correctly

### USB & ADB
- [x] ADB is functional
- [x] MTP export works
- [ ] ADB sideload works
- [ ] USB keyboard/mouse works over OTG


## Flash

```bash
fastboot flash vendor_boot <OrangeFox-vendor_boot-image>.img
fastboot reboot recovery
```

CI names the repacked vendor_boot image after the generated OrangeFox zip (same basename, `.img`).

## Notes

- Only safe slot images are exposed for backup/flash: `boot`, `init_boot`, `vendor_boot`, `dtbo`, `vbmeta`, `vbmeta_system`, and `vbmeta_vendor`. `metadata` is backup-only. Firmware and identity partitions are intentionally not listed.
- `FRP` appears only in Wipe > Advanced Wipe (no backup, no flash) and maps to `/dev/block/by-name/frp`.
- Keep `/metadata` on f2fs and never reformat the Trustonic SFS.
- The AVB footer is a zero-salt test footer; unlocked bootloaders warn and continue.
- Vibration is a known OrangeFox 14.1 issue.

## Credits

- OrangeFox Recovery Project and TeamWin
- Nothing for the kernel source and firmware
