# OrangeFox Recovery for Nothing CMF Phone 2 Pro (Galaga)

Unofficial OrangeFox 14.1 recovery for the Nothing CMF Phone 2 Pro (`Galaga`, model `A001`, MediaTek MT6878). The device has no recovery partition, so recovery is packed into `vendor_boot` while the stock platform fragment is kept for normal boot.

![Nothing CMF Phone 2 Pro](https://fdn2.gsmarena.com/vv/pics/nothing/nothing-cmf-phone-2-pro-1.jpg)

## Device specifications

| | |
|---|---|
| SoC | MediaTek Dimensity 7300 Pro (MT6878) |
| CPU | 4 x 2.5 GHz Cortex-A78 + 4 x 2.0 GHz Cortex-A55 |
| GPU | Mali-G615 MC2 |
| RAM / storage | 8 GB / 128-256 GB |
| Display | 1080 x 2392, 6.77 in, 60/120 Hz |
| Battery | 5000 mAh |
| Shipped | Android 15, NothingOS 3.2 |
| Current | Android 16, NothingOS 4.1, `B4.1-261028-1604` |
| Vendor | Android 14, SDK 34 |

## Status

Initial bring-up. It builds a flashable `vendor_boot`; on-device checks are still pending.

## Checks

Blocking checks

    [ ] Correct screen/recovery size
    [ ] Working Touch, screen
    [ ] Backup to internal/microSD
    [ ] Restore from internal/microSD
    [ ] reboot to system
    [ ] ADB

Medium checks

    [ ] update.zip sideload
    [ ] UI colors (red/blue inversions)
    [ ] Screen goes off and on
    [ ] F2FS/EXT4 Support, exFAT/NTFS where supported
    [ ] all important partitions listed in mount/backup lists
    [ ] backup/restore to/from external (USB-OTG) storage
    [ ] decrypt /data
    [ ] Correct date
    [ ] USB-OTG (flash drive)

Minor checks

    [ ] MTP export
    [ ] reboot to bootloader
    [ ] reboot to recovery
    [ ] poweroff
    [ ] battery level
    [ ] temperature
    [ ] encrypted backups
    [ ] input devices via USB (USB-OTG) - keyboard and mouse
    [ ] USB mass storage export
    [ ] set brightness
    [ ] vibrate
    [ ] screenshot
    [ ] partition SD card (No SD card slot)
    [ ] Fastbootd


## Flash

```bash
fastboot flash vendor_boot vendor_boot-ofox-galaga-<run>.img
fastboot reboot recovery
```

## Notes

- Keep `/metadata` on f2fs and never reformat the Trustonic SFS.
- The AVB footer is a zero-salt test footer; unlocked bootloaders warn and continue.

## Credits

- OrangeFox Recovery Project and TeamWin
- Nothing for the kernel source and firmware
