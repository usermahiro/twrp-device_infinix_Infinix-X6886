#
# Copyright (C) 2022 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#

DEVICE_PATH := device/infinix/Infinix-X6886

# Inherit from mt6789-common
include device/transsion/mt6789-common/BoardConfigCommon.mk

# Assert
TARGET_OTA_ASSERT_DEVICE := Infinix-X6886

# Init
TARGET_INIT_VENDOR_LIB := libinit_Infinix-X6886
TARGET_RECOVERY_DEVICE_MODULES += libinit_Infinix-X6886

# TWRP Configs
TW_DEVICE_VERSION := X6886_by_rama982
TW_THEME := portrait_hdpi


# OrangeFox 14.1 integration. Hardware blobs and common support remain owned
# by mt6789-common; this tree only adds the OrangeFox product settings.
OF_SCREEN_H := 2400
OF_STATUS_INDENT_LEFT := 48
OF_STATUS_INDENT_RIGHT := 48
OF_CLOCK_POS := 1
OF_ALLOW_DISABLE_NAVBAR := 0
OF_QUICK_BACKUP_LIST := /boot:/data
OF_ENABLE_LPTOOLS := 1
OF_NO_TREBLE_COMPATIBILITY_CHECK := 1
OF_ENABLE_ALL_PARTITION_TOOLS := 1
OF_FORCE_CASEFOLDING := 1
OF_DEFAULT_KEYMASTER_VERSION := 4.1
OF_WIPE_METADATA_AFTER_DATAFORMAT := 1
OF_LOOP_DEVICE_ERRORS_TO_LOG := 1
OF_USE_AIDL_BOOT_CONTROL := 1
OF_SUPPORT_VBMETA_AVB2_PATCHING := 1
OF_FORCE_PREBUILT_KERNEL := 1
OF_USE_GREEN_LED := 0
OF_USE_LZ4_COMPRESSION := 1
OF_FLASHLIGHT_ENABLE := 1
OF_MAINTAINER := rama982
