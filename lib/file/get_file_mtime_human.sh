#!/bin/sh
# lib/file/get_file_mtime_human.sh - Get file modification time as human-readable string (POSIX-compliant)
# Sourced by git-setup.sh - requires has_gnu_stat.sh

# Get file modification time as human-readable string
# Usage: time_str=$(_gs_get_file_mtime_human "$file")
# Returns: timestamp string on stdout, or empty string on failure (always exit 0 to avoid set -e)
_gs_get_file_mtime_human() {
	_file="$1"

	# Validate input
	[ -z "${_file}" ] && return 0
	[ ! -e "${_file}" ] && return 0

	if _gs_has_gnu_stat; then
		stat -c %y "${_file}" 2>/dev/null || true
	else
		stat -f %Sm "${_file}" 2>/dev/null || true
	fi
}
