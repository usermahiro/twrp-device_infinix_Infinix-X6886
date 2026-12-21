#!/bin/bash
#
#	This file is part of the OrangeFox Recovery Project
# 	Copyright (C) 2024-2025 The OrangeFox Recovery Project
#
#	OrangeFox is free software: you can redistribute it and/or modify
#	it under the terms of the GNU General Public License as published by
#	the Free Software Foundation, either version 3 of the License, or
#	any later version.
#
#	OrangeFox is distributed in the hope that it will be useful,
#	but WITHOUT ANY WARRANTY; without even the implied warranty of
#	MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
#	GNU General Public License for more details.
#
# 	This software is released under GPL version 3 or any later version.
#	See <http://www.gnu.org/licenses/>.
#
# 	Please maintain this if you use this script or any part of it
#

fetch_mt6789_common_repo() {
	local URL=https://github.com/ramabondanp/twrp-device_transsion_mt6789-common.git
	local common="$1/device/transsion/mt6789-common"
	if [ ! -d "$common" ]; then
		echo "Cloning $URL ... to $common"
		git clone "$URL" -b twrp-16.0-tos16 "$common" || return 1
	else
		echo "Device common repository: \"$common\" found ..."
	fi
	if [ ! -e "$common/.git" ]; then
		echo "ERROR: $common is not a Git checkout." >&2
		return 1
	fi
	local branch
	branch=$(git -C "$common" branch --show-current) || return 1
	if [ "$branch" != twrp-16.0-tos16 ]; then
		echo "ERROR: Common tree must be on twrp-16.0-tos16 (found: ${branch:-detached HEAD})." >&2
		return 1
	fi
}

apply_X6886_patch() {
	local tree="$1"
	local patch="$2"
	if git -C "$tree" apply --reverse --check "$patch" >/dev/null 2>&1; then
		echo "Already applied: $(basename "$patch")"
	elif git -C "$tree" apply --check "$patch"; then
		git -C "$tree" apply "$patch" || return 1
		echo "Applied: $(basename "$patch")"
	else
		echo "ERROR: Cannot apply $patch to $tree; resolve the conflict first." >&2
		return 1
	fi
}

setup_X6886() {
	local root
	root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../../.." && pwd) || return 1

	# mt6789-common
	fetch_mt6789_common_repo "$root" || return 1

	# this branch-specific recovery patch.
	apply_X6886_patch "$root/bootable/recovery" \
		"$root/device/infinix/Infinix-X6886/patches/0001-OrangeFox14-vibration.patch" || return 1

	# OrangeFox build use BOARD_RAMDISK_USE_ZSTD
	apply_X6886_patch "$root/build/make" \
		"$root/device/infinix/Infinix-X6886/patches/0002-OrangeFox14-zstd-ramdisk.patch" || return 1

	# mounts are released and before Decrypt_Data() waits on KeyMint.
	apply_X6886_patch "$root/bootable/recovery" \
		"$root/device/infinix/Infinix-X6886/patches/0003-OrangeFox14-storage-ready.patch" || return 1

	# Preserve Trustonic AIDL Gatekeeper HardwareAuthToken fields directly in
	apply_X6886_patch "$root/system/vold" \
		"$root/device/infinix/Infinix-X6886/patches/0004-OrangeFox14-fbe-auth-token.patch" || return 1

	# /system/etc/vintf/manifest/ libvintf@8.0 rejects it there.
	apply_X6886_patch "$root/hardware/interfaces" \
		"$root/device/infinix/Infinix-X6886/patches/0005-OrangeFox14-health-hal-vintf.patch" || return 1

	# Adapt mt6789-common's Android 16 (libvintf@9.0) VINTF manifests for
	apply_X6886_patch "$root/device/transsion/mt6789-common" \
		"$root/device/infinix/Infinix-X6886/patches/0006-OrangeFox14-common-vintf.patch" || return 1

	# Export std::__1::__libcpp_verbose_abort from recovery libc++.so for
	# stock Android 16 Trustonic/KeyMint/Boot HAL binaries.
	apply_X6886_patch "$root/external/libcxx" \
		"$root/device/infinix/Infinix-X6886/patches/0007-OrangeFox14-libcxx-verbose-abort.patch" || return 1

	# Export the Android 16 libbinder_ndk API (LIBBINDER_NDK36) required by
	# stock Android 16 Trustonic/KeyMint/Gatekeeper NDK HAL libraries.
	apply_X6886_patch "$root/frameworks/native" \
		"$root/device/infinix/Infinix-X6886/patches/0008-OrangeFox14-libbinder_ndk-ndk36-map.patch" || return 1

	# Use the Transsion torch_level interface exposed by the X6886 flashlight driver.
	apply_X6886_patch "$root/bootable/recovery" \
		"$root/device/infinix/Infinix-X6886/patches/0009-OrangeFox14-Transsion-torch-sysfs.patch" || return 1

	# Keep touch input draining from extending a frame to 500 ms during scrolling.
	apply_X6886_patch "$root/bootable/recovery" \
		"$root/device/infinix/Infinix-X6886/patches/0010-OrangeFox14-low-latency-touch-scroll.patch" || return 1
	echo "OK: All patched"
}

setup_X6886
