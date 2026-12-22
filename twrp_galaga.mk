#
# TWRP product configuration for the Nothing CMF Phone 2 Pro (Galaga).
#
# Device identifier
PRODUCT_DEVICE := galaga
PRODUCT_NAME := twrp_galaga
PRODUCT_BRAND := Nothing
PRODUCT_MODEL := A001
PRODUCT_MANUFACTURER := Nothing
PRODUCT_RELEASE_NAME := Nothing CMF Phone 2 Pro

# Device specific configs
$(call inherit-product, device/nothing/galaga/device.mk)

# Configure virtual_ab_ota/compression.mk
$(call inherit-product, $(SRC_TARGET_DIR)/product/virtual_ab_ota/compression.mk)

# TWRP uses the TWRP common vendor tree (provided by the TWRP manifest)
$(call inherit-product, vendor/twrp/config/common.mk)

# Configure emulated_storage.mk
$(call inherit-product, $(SRC_TARGET_DIR)/product/emulated_storage.mk)

# Configure base.mk
$(call inherit-product, $(SRC_TARGET_DIR)/product/base.mk)

# Configure core_64_bit_only.mk
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit_only.mk)

# FUSE passthrough
PRODUCT_PROPERTY_OVERRIDES += \
    persist.sys.fuse.passthrough.enable=true
