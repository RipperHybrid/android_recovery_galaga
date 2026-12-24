## OrangeFox fox_16.0 Build 1 (galaga)

Initial unofficial OrangeFox 16.0 recovery release for the Nothing CMF Phone 2 Pro (`galaga`, `A001`, MediaTek MT6878).

### What Works

- UI and touch, decryption, backup and restore, ADB, MTP, sideload, microSD, USB OTG, and flashlight.
- Packs recovery into `vendor_boot` while preserving the stock platform ramdisk fragment.
- Includes KernelSU and KernelSU Next support.
- Only safe slot images are exposed (firmware and identity partitions remain hidden).

### Differences from fox_14.1

- Built on the OrangeFox 16.0 (Android 16) base instead of 14.1 (Android 14).
- Targets API 35 shipping level and VNDK 36 (vs API 34 / VNDK 34 on `fox_14.1`).
- Drops the `fox_14.1` sideload USB restore patch and `OF_USE_AIDL_BOOT_CONTROL` toggle.

### Tested

- Base built from and tested on November stock firmware (`Android 16, NothingOS 4.1, B4.1-261028-1604`).
- Tested flashing recent ROMs:
  - `Lunaris-AOSP-Galaga-Community-3.12-GMS-2026080606.zip`
  - `MistOS-5.2-Stable-17.0-GAPPS-20261216-0926-Galaga-UNOFFICIAL.zip`
  - `Project_Infinity-X-4.2-Galaga-08.11.2026-GAPPS-UNOFFICIAL.zip`
  - `crDroidAndroid-17.0-20261205-Galaga-v13.2.zip`
- Not flash-tested yet: `Lineage-24.0-20261019-UNOFFICIAL-Galaga.zip`.

### Notes

- Keep `/metadata` on f2fs. Formatting it resets encryption keys, so only do it when wiping `/data`.
- Never format `persist`, as it holds device security keys.
- If a ROM flash fails, flash the matching `super_empty.img` from fastboot when provided and retry.
- Keep the Nothing Flash Tool and a matching stock `.ntpi` firmware package handy for recovery.
- If you hit an issue, follow the [Logs](https://github.com/RipperHybrid/android_recovery_galaga/blob/fox_16.0/README.md#logs) guide to pull logs and report what happened.
