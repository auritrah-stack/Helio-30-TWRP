$(call inherit-product, $(SRC_TARGET_DIR)/product/base.mk)
$(call inherit-product, vendor/twrp/config/common.mk)
$(call inherit-product, device/symphony/helio_30/device.mk)

PRODUCT_NAME := twrp_helio_30
PRODUCT_DEVICE := helio_30
PRODUCT_BRAND := Symphony
PRODUCT_MODEL := helio 30
PRODUCT_MANUFACTURER := Symphony
PRODUCT_RELEASE_NAME := Symphony Helio 30
