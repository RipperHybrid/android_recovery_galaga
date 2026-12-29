## OrangeFox 16.0 - R12.0 Build 2 (Galaga)

### Changes

- Made `.zip` installs ramdisk-only so your ROM's modules, DTB, and cmdline stay intact
- Re-signed rebuilt `.zip` packages
- Fixed Android booting SELinux permissive when using the standalone `.img`
- Added pre-ROM flash cleanup to clear stale `/metadata/ota` and prepare Virtual A/B non-snapshot sideloads (also runs after data wipes / `Format Data`, without touching `/data`)
- Protected `/metadata` from manual wipes while keeping `Format Data` working
- Switched recovery health HAL to AIDL and fixed its manifest path (fixes `fastbootd` startup, battery `getvar` desync, and keystore2/decrypt)
- Stopped `tee-1-1` log spam and set `ro.vndk.version=34` for `fastbootd`
- Lowered default vibration intensity (`20, 10, 40` ms)

### Notes

- On custom ROMs (like LineageOS 24), sideload the `.zip` from the ROM's own recovery (not from the standalone OrangeFox `.img`). The `.img` is for stock `B4.1-261028-1604` only
- Reinstall the `.zip` after a ROM switch or OTA
- Never format `/persist`
- Need help or hitting a bug? Share [logs](https://github.com/RipperHybrid/android_recovery_galaga/blob/fox_16.0/README.md#logs)

### Credits

- Thanks to [⚚ 𝔄𝔲𝔯𝔞](https://t.me/gilded_nugget) for testing and reporting the bug
