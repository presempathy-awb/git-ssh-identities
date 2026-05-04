#!/bin/sh
# lib/ssh/get_key_at_index.sh - Get key name at index (POSIX-compliant)
# Sourced by git-setup.sh - requires GS_EXISTING_KEYS_FILE

# Get key name at index (1-based)
# Usage: key=$(_gs_get_key_at_index 1)
# Returns: key name on stdout, or empty string if index out of range
_gs_get_key_at_index() {
	_index="$1"

	# Validate input
	[ -z "${_index}" ] && return 1
	[ "${_index}" -lt 1 ] && return 1

	if [ -n "$GS_EXISTING_KEYS_FILE" ] && [ -f "$GS_EXISTING_KEYS_FILE" ]; then
		sed -n "${_index}p" "$GS_EXISTING_KEYS_FILE"
	fi
}
