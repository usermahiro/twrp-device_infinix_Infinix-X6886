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
	if [ "$branch" != "twrp-16.0-tos16" ]; then
		echo "ERROR: Common tree must be on twrp-16.0-tos16 (found: ${branch:-detached HEAD})." >&2
		return 1
	fi
}

apply_X6886_patch() {
	local tree="$1"
	local patch="$2"
	local name="${patch#*/patches/}"
	if git -C "$tree" apply --reverse --check "$patch" >/dev/null 2>&1; then
		echo "Already applied: $name"
	elif git -C "$tree" apply --check "$patch"; then
		git -C "$tree" apply "$patch" || return 1
		echo "Applied: $name"
	else
		echo "ERROR: Cannot apply $patch to $tree; resolve the conflict first." >&2
		return 1
	fi
}

setup_X6886() {
	local root patches target
	root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../../.." && pwd) || return 1
	patches="$root/device/infinix/Infinix-X6886/patches"

	# mt6789-common
	fetch_mt6789_common_repo "$root" || return 1

	# Each patch mirrors the source tree it patches.
	local -a targets=(
		bootable/recovery              # vibration, storage-ready, torch, scrolling
		build/make                     # zstd ramdisk support
		system/vold                    # AIDL Gatekeeper FBE auth token
		system/libbase                 # boot HAL Join() symbol
		hardware/interfaces            # health HAL VINTF
		device/transsion/mt6789-common # VINTF compatibility
		external/libcxx                # __libcpp_verbose_abort export
		frameworks/native              # libbinder_ndk Android 16 API
	)
	for target in "${targets[@]}"; do
		apply_X6886_patch "$root/$target" "$patches/$target.patch" || return 1
	done

	echo "OK: All patched"
}

setup_X6886
