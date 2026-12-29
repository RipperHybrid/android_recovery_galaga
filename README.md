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

### Installer zip (recommended, stock and custom ROMs)

Flash `TWRP-14.1-Unofficial-Galaga-installer.zip` from TWRP or OrangeFox (Install -> Select zip). It replaces only the recovery ramdisk in both `vendor_boot` slots and keeps your ROM's own kernel modules, DTB, and cmdline intact.

> [!NOTE]
> The installer zip is unsigned and uses Python 3, so LineageOS recovery cannot flash it. Use the PC patcher below if you only have fastboot.

<details>
<summary>Fastboot on custom ROMs (PC patcher)</summary>

Extract the patcher from `-installer.zip` and patch your own ROM's `vendor_boot.img`:

```bash
unzip -p TWRP-14.1-Unofficial-Galaga-installer.zip installer/vendor_boot_swap.py > vendor_boot_swap.py
unzip -p TWRP-14.1-Unofficial-Galaga-installer.zip installer/recovery.cpio.lz4 > recovery.cpio.lz4
python3 vendor_boot_swap.py --patch rom_vendor_boot.img recovery.cpio.lz4 patched_vendor_boot.img

adb reboot bootloader
fastboot flash vendor_boot patched_vendor_boot.img
```

</details>

### Fastboot (img, stock only)

```bash
adb reboot bootloader
fastboot flash vendor_boot TWRP-14.1-Unofficial-Galaga-Stock.img
fastboot reboot recovery
```

> [!WARNING]
> `TWRP-14.1-Unofficial-Galaga-Stock.img` is built on NothingOS `B4.1-261028-1604` and replaces the entire `vendor_boot` partition. Do not flash it on custom ROMs.

## Notes

- Keep a backup of your current ROM's `vendor_boot.img` handy in case you need to revert.
- Reinstall `-installer.zip` after switching ROMs or taking an OTA so TWRP stays on the new slot.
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
- Nothing for the kernel source and firmware
- [Nothing Archive](https://github.com/spike0en/nothing_archive) for stock firmware images
- Maintainer: [**AshBorn**](https://t.me/Ripper_Hybrid)
