#!/bin/sh
# lib/sed/sed_delete.sh - Delete lines matching pattern (POSIX-compliant)
# Sourced by git-setup.sh - requires sed_inplace.sh

# Delete lines matching pattern (in-place)
# Usage: _gs_sed_delete "/pattern/d" "$file"
#    or: _gs_sed_delete "^prefix" "$file"  (will be wrapped in /pattern/d)
# Returns: 0 on success, 1 on failure
_gs_sed_delete() {
	_pattern="$1"
	_file="$2"

	# Validate inputs
	[ -z "${_pattern}" ] && return 1
	[ -z "${_file}" ] && return 1

	# If pattern doesn't end with 'd', wrap it
	case "${_pattern}" in
	*/d) ;;
	*) _pattern="/${_pattern}/d" ;;
	esac

	_gs_sed_inplace "${_pattern}" "${_file}" || return 1
	return 0
}
