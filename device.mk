#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

NOTE_PATH := device/samsung/gtanotexllte

# Inherit SM-T585 LTE + KEPLER GNSS + SM-T580 mainline base
$(call inherit-product, device/samsung/gtaxllte/device.mk)


# Audio: TinyHAL opens /vendor/etc/audio.<ro.product.vendor.device>.xml
PRODUCT_COPY_FILES += \
    device/samsung/gtaxllte/configs/audio/audio.gtaxllte.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio.gtanotexllte.xml

# Modem firmware symlinks matching exynos7870-gtanotexllte.dts
PRODUCT_PACKAGES += \
    gtanotexllte_modem_link \
    gtanotexllte_modem_nv_link

# USB OTG host & Android Open Accessory (headunit / USB dongle connectivity)
PRODUCT_COPY_FILES += \
    frameworks/native/data/etc/android.hardware.usb.host.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.usb.host.xml \
    frameworks/native/data/etc/android.hardware.usb.accessory.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.usb.accessory.xml

# Wacom W9019 EMR S Pen input device configuration
PRODUCT_COPY_FILES += \
    $(NOTE_PATH)/rootdir/usr/idc/Wacom_W9019_Digitizer.idc:$(TARGET_COPY_OUT_VENDOR)/usr/idc/Wacom_W9019_Digitizer.idc

# Dynamic-LBA OTA helper for SM-P585 / SM-P585Y regional PITs
PRODUCT_COPY_FILES += \
    $(NOTE_PATH)/ota/gtanotexl-ota.sh:install/bin/gtanotexl-ota.sh

# 3 GiB RAM Dalvik heap tuning (gtaxlwifi defaults to 2 GiB tablet heap)
PRODUCT_SYSTEM_PROPERTIES += \
    dalvik.vm.heapstartsize=16m \
    dalvik.vm.heapgrowthlimit=256m \
    dalvik.vm.heapsize=512m \
    dalvik.vm.heaptargetutilization=0.75 \
    dalvik.vm.heapminfree=2m \
    dalvik.vm.heapmaxfree=8m

# Stock SM-P585 QCA9377 2.4/5 GHz Wi-Fi (including Wi-Fi Direct) & Bluetooth firmware
$(call inherit-product-if-exists, vendor/samsung/gtanotexllte/gtanotexllte-vendor.mk)

# Wi-Fi overlay: learn country code from 802.11d scan results when no SIM is present
PRODUCT_PACKAGES += \
    GtanotexlWifiOverlay
