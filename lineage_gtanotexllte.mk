#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

GTAXL_VARIANT := lte

# Inherit from core 64-bit, telephony, and non-A/B base products
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit_only.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base_telephony.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/non_ab_device.mk)

# Common LineageOS tablet configuration
$(call inherit-product, vendor/lineage/config/common_full_tablet.mk)

# Device configuration
$(call inherit-product, device/samsung/gtanotexllte/device.mk)

PRODUCT_NAME := lineage_gtanotexllte
PRODUCT_DEVICE := gtanotexllte
PRODUCT_BRAND := samsung
PRODUCT_MANUFACTURER := Samsung
PRODUCT_MODEL := SM-P585Y
