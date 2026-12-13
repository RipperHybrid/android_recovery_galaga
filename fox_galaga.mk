#
# OrangeFox product configuration for the Nothing CMF Phone 2 Pro (Galaga).
#
# Device identifier
PRODUCT_DEVICE := galaga
PRODUCT_NAME := fox_galaga
PRODUCT_BRAND := Nothing
PRODUCT_MODEL := A001
PRODUCT_MANUFACTURER := Nothing
PRODUCT_RELEASE_NAME := Nothing CMF Phone 2 Pro

# Device specific configs
$(call inherit-product, device/nothing/galaga/device.mk)

# Configure virtual_ab_ota/compression.mk
$(call inherit-product, $(SRC_TARGET_DIR)/product/virtual_ab_ota/compression.mk)

# OrangeFox uses the TWRP common vendor tree (provided by the OFOX manifest)
$(call inherit-product, vendor/twrp/config/common.mk)

# Configure emulated_storage.mk
$(call inherit-product, $(SRC_TARGET_DIR)/product/emulated_storage.mk)

# Configure base.mk
$(call inherit-product, $(SRC_TARGET_DIR)/product/base.mk)

# Configure core_64_bit_only.mk
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit_only.mk)

# FUSE passthrough / vendor_boot recovery
PRODUCT_PROPERTY_OVERRIDES += \
    ro.twrp.vendor_boot=true \
    persist.sys.fuse.passthrough.enable=true

# The module_sdk CrashRecovery prebuilt validates its jar even without the apex
PRODUCT_APEX_SYSTEM_SERVER_JARS += com.android.crashrecovery:service-crashrecovery
