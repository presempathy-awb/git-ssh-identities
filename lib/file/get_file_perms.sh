#!/bin/sh
# lib/file/get_file_perms.sh - Get file permissions as octal (POSIX-compliant)
# Sourced by git-setup.sh - requires has_gnu_stat.sh

# Get file permissions as octal (e.g., "600", "700")
# Usage: perms=$(_gs_get_file_perms "$file")
# Returns: permissions on stdout, or empty string on failure (always exit 0 to avoid set -e)
_gs_get_file_perms() {
	_file="$1"

	# Validate input
	[ -z "${_file}" ] && return 0
	[ ! -e "${_file}" ] && return 0

	if _gs_has_gnu_stat; then
		stat -c %a "${_file}" 2>/dev/null || true
	else
		stat -f %Lp "${_file}" 2>/dev/null || true
	fi
}
