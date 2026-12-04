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

## Build

From the device tree root:

```bash
export DT="$PWD"
git clone --depth=1 https://gitlab.com/OrangeFox/sync.git ~/ofox-sync
cd ~/ofox-sync
bash ./orangefox_sync.sh --branch 14.1 --path ~/ofox-build

cd "$DT"
mkdir -p ~/ofox-build/device/nothing/Galaga
rsync -a --exclude .git --exclude local ./ ~/ofox-build/device/nothing/Galaga/

cd ~/ofox-build
source build/envsetup.sh
lunch fox_Galaga-ap2a-eng
mka adbd vendorbootimage -j"$(nproc --all)"
bash device/nothing/Galaga/repack-stock-vendor-boot.sh
```

Result: `out/target/product/Galaga/vendor_boot-twrp-Galaga.img`. Pass `--enforcing` to the repack script to drop the permissive boot argument.

## Flash

```bash
fastboot flash vendor_boot vendor_boot-twrp-Galaga.img
fastboot reboot recovery
```

## Notes

- Keep `/metadata` on f2fs and never reformat the Trustonic SFS.
- The AVB footer is a zero-salt test footer; unlocked bootloaders warn and continue.

## Credits

- OrangeFox Recovery Project and TeamWin
- Nothing for the kernel source and firmware
