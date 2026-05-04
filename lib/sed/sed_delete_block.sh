#!/bin/sh
# lib/sed/sed_delete_block.sh - Delete lines between two patterns (POSIX-compliant)
# Sourced by git-setup.sh - requires sed_inplace.sh

# Delete lines between two patterns (inclusive)
# Usage: _gs_sed_delete_block "/START/" "/END/" "$file"
# Returns: 0 on success, 1 on failure
_gs_sed_delete_block() {
	_start_pattern="$1"
	_end_pattern="$2"
	_file="$3"

	# Validate inputs
	[ -z "${_start_pattern}" ] && return 1
	[ -z "${_end_pattern}" ] && return 1
	[ -z "${_file}" ] && return 1

	_gs_sed_inplace "${_start_pattern},${_end_pattern}d" "${_file}" || return 1
	return 0
}
