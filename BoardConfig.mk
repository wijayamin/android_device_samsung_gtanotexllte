#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

# Inherit the LTE base (gtaxllte -> gtaxlwifi -> mainline/common)
include device/samsung/gtaxllte/BoardConfig.mk

# Device-specific mainline kernel DTB (3 GiB RAM, shifted modem/GNSS reserved
# memory, Wacom W9019 S Pen, SM-P585 HX8279-D panel timings)
GTAXL_DTB_NAME := exynos7870-gtanotexllte
TARGET_KERNEL_CONFIG_EXT += device/samsung/gtanotexllte/configs/kernel/gtanotexllte.config

# OTA assertions & dynamic-LBA releasetools (supports SM-P585Y regional PITs)
TARGET_OTA_ASSERT_DEVICE := gtanotexllte,gtaxllte,gtaxlwifi
TARGET_RELEASETOOLS_EXTENSIONS := device/samsung/gtanotexllte

# SELinux additions for Wacom W9019 / gtanotexllte
BOARD_VENDOR_SEPOLICY_DIRS += device/samsung/gtanotexllte/sepolicy/vendor

# Vendor blobs (stock SM-P585 QCA9377 2.4/5 GHz Wi-Fi & Bluetooth firmware)
-include vendor/samsung/gtanotexllte/BoardConfigVendor.mk

# VINTF: declare shannond AIDL IMS HAL in the device framework compatibility matrix
DEVICE_FRAMEWORK_COMPATIBILITY_MATRIX_FILE += device/samsung/gtanotexllte/configs/vintf/framework_compatibility_matrix.xml

# Wi-Fi: provide nl80211 driver_cmd (COUNTRY -> NL80211_CMD_REQ_SET_REG) so
# ISupplicantStaIface.setCountryCode succeeds and 5 GHz SoftAP is unlocked.
BOARD_WPA_SUPPLICANT_PRIVATE_LIB := lib_driver_cmd_gtanotexl

# Default fallback Wi-Fi regulatory country code when no SIM card or nearby AP
# country IE is available (automatically overridden by telephony/802.11d).
BOARD_KERNEL_CMDLINE += androidboot.wificountrycode=US
