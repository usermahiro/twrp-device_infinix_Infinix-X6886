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
	local device_dir root patches patch rel target
	local found=0
	device_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd) || return 1
	root=$(cd -- "$device_dir/../../.." && pwd) || return 1
	patches="$device_dir/patches"

	if [ ! -d "$patches" ]; then
		echo "ERROR: Patches directory not found: $patches" >&2
		return 1
	fi

	# Auto-discover patches mirroring their target source-tree paths.
	while IFS= read -r patch; do
		[ -n "$patch" ] || continue
		found=$((found + 1))
		rel="${patch#"$patches"/}"
		target="${rel%.patch}"
		if [ ! -d "$root/$target" ]; then
			echo "ERROR: Target repository not found: $root/$target (for $rel)" >&2
			return 1
		fi
		apply_X6886_patch "$root/$target" "$patch" || return 1
	done < <(find "$patches" -type f -name '*.patch' | LC_ALL=C sort)

	if [ "$found" -eq 0 ]; then
		echo "ERROR: No patch files found under $patches" >&2
		return 1
	fi

	echo "OK: All patched ($found)"
}

setup_X6886
