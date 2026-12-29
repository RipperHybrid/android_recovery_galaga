# OrangeFox Recovery for Nothing CMF Phone 2 Pro (Galaga)

![OrangeFox Recovery for Nothing CMF Phone 2 Pro (galaga)](.github/resources/banner.png)

Unofficial OrangeFox 16.0 recovery for the Nothing CMF Phone 2 Pro (`galaga`, model `A001`, MediaTek MT6878). Because the device has no dedicated recovery partition, recovery lives inside `vendor_boot`.

Tested on NothingOS `B4.1-261028-1604` (Android 16 / OrangeFox 16.0 base, API 35 / VNDK 36). See [CHANGELOG.md](CHANGELOG.md) for tested ROMs.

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

## Flash

Download the latest build from [Releases](https://github.com/RipperHybrid/android_recovery_galaga/releases). Your bootloader must be unlocked.

### ADB sideload (zip, recommended)

Sideload from your **ROM's own recovery** (not from the standalone OrangeFox `.img`). The `.zip` keeps whatever `vendor_boot` is already installed and swaps only the recovery ramdisk, so sideloading on top of the stock `.img` keeps stock's modules, DTB, and cmdline.

```bash
adb reboot recovery
adb sideload OrangeFox-Unofficial-galaga-fox_16.0.zip
```

### Fastboot (img, stock only)

```bash
adb reboot bootloader
fastboot flash vendor_boot OrangeFox-Unofficial-galaga-fox_16.0.img
fastboot reboot recovery
```

> [!WARNING]
> The standalone `.img` is built on NothingOS `B4.1-261028-1604` and replaces the entire `vendor_boot` partition. On custom ROMs (such as LineageOS 24), use the `.zip` above to avoid issues like low-brightness screen flickering.

## Notes

- Keep a backup of your current ROM's `vendor_boot.img` handy in case you need to revert.
- Reinstall the `.zip` after switching ROMs or taking an OTA so OrangeFox stays on the new slot.
- Only safe slot images are exposed. Firmware and identity partitions are intentionally hidden.
- Keep `/metadata` on f2fs and never format `/persist` (holds device security keys).

## Logs

Pull logs over ADB and share them with your ROM/firmware version when reporting bugs to [AshBorn](https://t.me/Ripper_Hybrid):

```bash
adb pull /data/recovery/log.gz
adb pull /data/recovery/last_log.gz
```

## FAQ

<details>
<summary>Failed to decrypt <code>user 10</code>?</summary>

Private Space creates a separate user (`user 10`) with its own password. Decrypt it separately using your Private Space password instead of your main lock screen password.

</details>

<details>
<summary>ROM sideload or flash failed?</summary>

Flash the ROM's matching `super_empty.img` from fastboot when the ROM provides one, then retry.

</details>

<details>
<summary>What should I keep handy for unbricking?</summary>

Keep the Nothing Flash Tool and a matching stock `.ntpi` firmware package for your device.

</details>

<details>
<summary>Device shows "Press Power Button To Boot" and will not boot normally?</summary>

Boot to bootloader and run `fastboot oem cdms fix`, then reboot.

</details>

<details>
<summary>Where do I report bugs or get help?</summary>

Report recovery bugs with [logs](#logs) to [AshBorn](https://t.me/Ripper_Hybrid). For general CMF Phone 2 Pro help, join [CMFPhone2_Global](https://t.me/CMFPhone2_Global).

</details>

## Credits

- OrangeFox Recovery Project and TeamWin
- Nothing for the kernel source and firmware
- [Nothing Archive](https://github.com/spike0en/nothing_archive) for stock firmware images
- Maintainer: [**AshBorn**](https://t.me/Ripper_Hybrid)
