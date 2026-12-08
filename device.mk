DEVICE_PATH := device/nothing/galaga

# API
# The build platform is Android 14 (SDK 34) and the stock vendor is SDK 34.
# A PRODUCT_SHIPPING_API_LEVEL above the platform SDK trips the
# BOARD_SYSTEMSDK_VERSIONS check in build/make/core/config.mk during lunch.
PRODUCT_SHIPPING_API_LEVEL := 34
PRODUCT_TARGET_VNDK_VERSION := 34
PRODUCT_OTA_ENFORCE_VINTF_KERNEL_REQUIREMENTS := false

# A/B
AB_OTA_UPDATER := true
AB_OTA_PARTITIONS += \
    boot \
    product \
    system \
    system_ext \
    vendor \
    odm \
    vendor_boot \
    system_dlkm \
    vendor_dlkm

PRODUCT_PACKAGES += \
    update_engine \
    update_engine_sideload \
    update_verifier \
    otapreopt_script \
    checkpoint_gc

AB_OTA_POSTINSTALL_CONFIG += \
    RUN_POSTINSTALL_system=true \
    POSTINSTALL_PATH_system=system/bin/otapreopt_script \
    FILESYSTEM_TYPE_system=$(BOARD_SYSTEMIMAGE_FILE_SYSTEM_TYPE) \
    POSTINSTALL_OPTIONAL_system=true

AB_OTA_POSTINSTALL_CONFIG += \
    RUN_POSTINSTALL_vendor=true \
    POSTINSTALL_PATH_vendor=bin/checkpoint_gc \
    FILESYSTEM_TYPE_vendor=$(BOARD_VENDORIMAGE_FILE_SYSTEM_TYPE) \
    POSTINSTALL_OPTIONAL_vendor=true

# Additional Target Libraries
TARGET_RECOVERY_DEVICE_MODULES += \
    android.hardware.graphics.common@1.0 \
    libion \
    libxml2

TW_RECOVERY_ADDITIONAL_RELINK_LIBRARY_FILES += \
    $(TARGET_OUT_SHARED_LIBRARIES)/android.hardware.graphics.common@1.0.so \
    $(TARGET_OUT_SHARED_LIBRARIES)/libion.so \
    $(TARGET_OUT_SHARED_LIBRARIES)/libxml2.so

# Bootctrl
PRODUCT_PACKAGES += \
    android.hardware.boot@1.2-mtkimpl

# Dynamic
PRODUCT_USE_DYNAMIC_PARTITIONS := true

# DRM
PRODUCT_PACKAGES += \
    android.hardware.drm@1.4

# Health
PRODUCT_PACKAGES += \
    android.hardware.health@2.1-impl \
    android.hardware.health@2.1-service

# MTK plpath utils
PRODUCT_PACKAGES += \
    mtk_plpath_utils

# HIDL Service
PRODUCT_ENFORCE_VINTF_MANIFEST := true

# Recovery ramdisk overlay
# Use DEVICE_PATH, not $(call my-dir): product makefiles are parsed before
# my-dir is available, which silently expanded to "/recovery/root" in CI.
PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/recovery/root/init.recovery.mt6878.rc:$(TARGET_COPY_OUT_RECOVERY)/root/init.recovery.mt6878.rc \
    $(DEVICE_PATH)/recovery/root/system/bin/galaga_tee_prep.sh:$(TARGET_COPY_OUT_RECOVERY)/root/system/bin/galaga_tee_prep.sh \
    $(DEVICE_PATH)/recovery/root/system/bin/galaga_flashlight.sh:$(TARGET_COPY_OUT_RECOVERY)/root/system/bin/galaga_flashlight.sh \
    $(DEVICE_PATH)/recovery/root/system/bin/galaga_usb_drp.sh:$(TARGET_COPY_OUT_RECOVERY)/root/system/bin/galaga_usb_drp.sh \
    $(DEVICE_PATH)/recovery/root/system/bin/mtk_plpath_utils:$(TARGET_COPY_OUT_RECOVERY)/root/system/bin/mtk_plpath_utils \
    $(DEVICE_PATH)/recovery/root/system/etc/twrp.flags:$(TARGET_COPY_OUT_RECOVERY)/root/system/etc/twrp.flags \
    $(DEVICE_PATH)/recovery/root/system/etc/vintf/manifest.xml:$(TARGET_COPY_OUT_RECOVERY)/root/system/etc/vintf/manifest.xml \
    $(call find-copy-subdir-files,*,$(DEVICE_PATH)/recovery/root/vendor/app,$(TARGET_COPY_OUT_RECOVERY)/root/vendor/app) \
    $(call find-copy-subdir-files,*,$(DEVICE_PATH)/recovery/root/vendor/bin,$(TARGET_COPY_OUT_RECOVERY)/root/vendor/bin) \
    $(call find-copy-subdir-files,*,$(DEVICE_PATH)/recovery/root/vendor/etc,$(TARGET_COPY_OUT_RECOVERY)/root/vendor/etc) \
    $(call find-copy-subdir-files,*,$(DEVICE_PATH)/recovery/root/vendor/lib64,$(TARGET_COPY_OUT_RECOVERY)/root/vendor/lib64) \
    $(call find-copy-subdir-files,*,$(DEVICE_PATH)/prebuilt/firmware,$(TARGET_COPY_OUT_RECOVERY)/root/lib/firmware) \
    $(call find-copy-subdir-files,*,$(DEVICE_PATH)/prebuilt/firmware,$(TARGET_COPY_OUT_RECOVERY)/root/vendor/firmware)

# fastbootd
PRODUCT_PACKAGES += \
    fastbootd

# Additional Libraries
TARGET_RECOVERY_DEVICE_MODULES += \
    libkeymaster4 \
    libkeymaster41 \
    libpuresoftkeymasterdevice

RECOVERY_LIBRARY_SOURCE_FILES += \
    $(TARGET_OUT_SHARED_LIBRARIES)/libkeymaster4support.so \
    $(TARGET_OUT_SHARED_LIBRARIES)/libkeymaster4_1support.so \
    $(TARGET_OUT_SHARED_LIBRARIES)/libpuresoftkeymasterdevice.so
