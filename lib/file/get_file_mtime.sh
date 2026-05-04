#!/bin/sh
# lib/file/get_file_mtime.sh - Get file modification time as Unix timestamp (POSIX-compliant)
# Sourced by git-setup.sh - requires has_gnu_stat.sh

# Get file modification time as Unix timestamp
# Usage: mtime=$(_gs_get_file_mtime "$file")
# Returns: timestamp on stdout, or empty string on failure (always exit 0 to avoid set -e)
_gs_get_file_mtime() {
	_file="$1"

	# Validate input
	[ -z "${_file}" ] && return 0
	[ ! -e "${_file}" ] && return 0

	if _gs_has_gnu_stat; then
		stat -c %Y "${_file}" 2>/dev/null || true
	else
		stat -f %m "${_file}" 2>/dev/null || true
	fi
}
