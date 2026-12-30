# TWRP Recovery for Nothing CMF Phone 2 Pro (Galaga)

![TWRP Recovery for Nothing CMF Phone 2 Pro (Galaga)](.github/resources/banner.png)

Unofficial, experimental TWRP 14.1 recovery for the Nothing CMF Phone 2 Pro (`Galaga`, model `A001`, MediaTek MT6878) with AIDL KeyMint 3.0 and Gatekeeper decryption support. Because the device has no dedicated recovery partition, recovery lives inside `vendor_boot`.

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

Download the latest files from [Releases](https://github.com/RipperHybrid/android_recovery_galaga/releases). Your bootloader must be unlocked.

### ADB sideload (zip, recommended)

Sideload from your **ROM's own recovery** (not from the standalone `.img`). The signed installer zip uses bundled `magiskboot` (no Python required) to replace only the recovery ramdisk inside `vendor_boot` and keeps your ROM's own kernel modules, DTB, and cmdline intact. Works from LineageOS Recovery, TWRP, and OrangeFox.

```bash
adb reboot recovery
adb sideload TWRP-14.1-Unofficial-Galaga-Universal.zip
```

> [!NOTE]
> On release-keys LineageOS Recovery, whole-file signature verification may prompt to install anyway because it only trusts the ROM's own keys.

### Fastboot (img, stock only)

```bash
adb reboot bootloader
fastboot flash vendor_boot TWRP-14.1-Unofficial-Galaga-Stock.img
fastboot reboot recovery
```

> [!WARNING]
> `TWRP-14.1-Unofficial-Galaga-Stock.img` is built on NothingOS `B4.1-261028-1604` and replaces the entire `vendor_boot` partition. On custom ROMs (such as LineageOS 24), use the `.zip` above to avoid issues like low-brightness screen flickering.

## Notes

- Keep a backup of your current ROM's `vendor_boot.img` handy in case you need to revert.
- Reinstall the `.zip` after switching ROMs or taking an OTA so TWRP stays on the new slot.
- Only safe slot images are exposed. Firmware and identity partitions are intentionally hidden.
- Keep `/metadata` on f2fs and never format `/persist` (holds device security keys).

## Logs

Pull logs over ADB and share them with your ROM/firmware version when reporting bugs to [AshBorn](https://t.me/Ripper_Hybrid):

```bash
adb pull /tmp/recovery.log
adb pull /sdcard/TWRP/logs/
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

- TeamWin Recovery Project
- Universal installer adapted from OrangeFox Recovery Project (DarthJabba9, Ctapchuk)
- Nothing for the kernel source and firmware
- [Nothing Archive](https://github.com/spike0en/nothing_archive) for stock firmware images
- Maintainer: [**AshBorn**](https://t.me/Ripper_Hybrid)
