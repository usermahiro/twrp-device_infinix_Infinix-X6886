#
# Copyright (C) 2022 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#

# Inherit from Infinix-X6886 device
$(call inherit-product, device/infinix/Infinix-X6886/device.mk)
$(call inherit-product, vendor/twrp/config/common.mk)

PRODUCT_NAME := fox_X6886
PRODUCT_DEVICE := Infinix-X6886
PRODUCT_BRAND := Infinix
PRODUCT_MODEL := Infinix X6886
PRODUCT_MANUFACTURER := INFINIX
PRODUCT_GMS_CLIENTID_BASE := android-transsion
