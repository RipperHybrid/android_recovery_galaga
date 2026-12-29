#
#    This file is part of the OrangeFox Recovery Project
#     Copyright (C) 2024 The OrangeFox Recovery Project
#
#    OrangeFox is free software: you can redistribute it and/or modify
#    it under the terms of the GNU General Public License as published by
#    the Free Software Foundation, either version 3 of the License, or
#    any later version.
#
#    OrangeFox is distributed in the hope that it will be useful,
#    but WITHOUT ANY WARRANTY; without even the implied warranty of
#    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
#    GNU General Public License for more details.
#
#     This software is released under GPL version 3 or any later version.
#    See <http://www.gnu.org/licenses/>.
#
#     Please maintain this if you use this script or any part of it
#
FDEVICE="galaga"

fox_get_target_device() {
local chkdev=$(echo "$BASH_SOURCE" | grep -iw galaga)
   if [ -n "$chkdev" ]; then
      FOX_BUILD_DEVICE="$FDEVICE"
   else
      chkdev=$(set | grep BASH_ARGV | grep -iw galaga)
      [ -n "$chkdev" ] && FOX_BUILD_DEVICE="$FDEVICE"
   fi
}

if [ -z "$1" -a -z "$FOX_BUILD_DEVICE" ]; then
   fox_get_target_device
fi

if [ "$(echo "$1" | tr '[:upper:]' '[:lower:]')" = "$FDEVICE" -o "$FOX_BUILD_DEVICE" = "$FDEVICE" ]; then
    # Locale
    export TW_DEFAULT_LANGUAGE="en"
    export LC_ALL="C"
    export OF_DEFAULT_TIMEZONE="IST-5:30" # POSIX TZ: IST is UTC+5:30, so the sign is inverted

    # Apparently Recommended exports?
    export FOX_USE_DATA_RECOVERY_FOR_SETTINGS=1
    export OF_NO_TREBLE_COMPATIBILITY_CHECK=1

    # Device Specifics
    export TARGET_DEVICE_ALT="Galaga, A001"
    export FOX_AB_DEVICE=1

    # Behavior
    export FOX_ALLOW_EARLY_SETTINGS_LOAD=1
    export OF_UNMOUNT_SDCARDS_BEFORE_REBOOT=1
    export OF_UNBIND_SDCARD_F2FS=1
    export OF_USE_DMCTL=1
    export OF_USE_AIDL_BOOT_CONTROL=1
    export OF_LOOP_DEVICE_ERRORS_TO_LOG=1
    export OF_VIBRATION_DEFAULTS="20,10,40" # button,keyboard,action (ms)

    # Lights
    export OF_FLASHLIGHT_ENABLE=1
    export OF_USE_GREEN_LED=0
    export OF_FL_PATH1="/tmp/flashlight" # MTK flashlight_core is bridged to this dir by galaga_flashlight.sh

    # Display
    export OF_SCREEN_H=2400
    export OF_STATUS_H=90
    export OF_STATUS_INDENT_LEFT=48
    export OF_STATUS_INDENT_RIGHT=48
    export OF_CLOCK_POS=1
    export OF_HIDE_NOTCH=1
    export OF_USE_LOCKSCREEN_BUTTON=1
    export OF_NO_SPLASH_CHANGE=1

    # Tools
    export FOX_USE_BASH_SHELL=1
    export FOX_ASH_IS_BASH=1
    export FOX_USE_TAR_BINARY=1
    export FOX_USE_SED_BINARY=1
    export FOX_USE_XZ_UTILS=1
    export FOX_REPLACE_TOOLBOX_GETPROP=1
    export FOX_EXCLUDE_NANO_EDITOR=1
    export OF_ENABLE_LPTOOLS=1
    export FOX_ENABLE_KERNELSU_SUPPORT=1
    export FOX_ENABLE_KERNELSU_NEXT_SUPPORT=1
    export FOX_DELETE_AROMAFM=1

    export OF_DEFAULT_KEYMASTER_VERSION=4.1
    export OF_KEEP_DM_VERITY=1
    export OF_FBE_METADATA_MOUNT_IGNORE=1

    # Version / maintainer
    export FOX_MAINTAINER_PATCH_VERSION="2"
    export OF_MAINTAINER="AshBorn"

    # Virtual A/B (dynamic partitions + vendor_boot recovery)
    export FOX_TARGET_DEVICES="galaga,Galaga,A001"
    export FOX_VIRTUAL_AB_DEVICE=1
    export FOX_VENDOR_BOOT_RECOVERY=1
    export FOX_INSTALLER_VENDOR_BOOT_RAMDISK_INSTALL=1
    export OF_NO_REFLASH_CURRENT_ORANGEFOX=1
    export OF_FORCE_PREBUILT_KERNEL=1

    # Build VARs
    if [ -n "$FOX_BUILD_LOG_FILE" -a -f "$FOX_BUILD_LOG_FILE" ]; then
        export | grep "FOX" >> $FOX_BUILD_LOG_FILE
        export | grep "OF_" >> $FOX_BUILD_LOG_FILE
        export | grep "TARGET_" >> $FOX_BUILD_LOG_FILE
        export | grep "TW_" >> $FOX_BUILD_LOG_FILE
    fi
fi
#
