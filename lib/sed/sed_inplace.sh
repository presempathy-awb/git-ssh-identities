#!/bin/sh
# lib/sed/sed_inplace.sh - In-place sed that works on GNU and BSD (POSIX-compliant)
# Sourced by git-setup.sh - requires has_gnu_sed.sh

# In-place sed that works on both GNU and BSD
# Usage: _gs_sed_inplace "s/old/new/" "$file"
# Returns: 0 on success, 1 on failure
_gs_sed_inplace() {
	_pattern="$1"
	_file="$2"

	# Validate inputs
	[ -z "${_pattern}" ] && return 1
	[ -z "${_file}" ] && return 1
	[ ! -f "${_file}" ] && return 1

	if _gs_has_gnu_sed; then
		sed -i "${_pattern}" "${_file}" 2>/dev/null || return 1
	else
		sed -i '' "${_pattern}" "${_file}" 2>/dev/null || return 1
	fi
	return 0
}
