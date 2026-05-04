#!/bin/sh
# lib/ssh/get_key_count.sh - Get count of discovered SSH keys (POSIX-compliant)
# Sourced by git-setup.sh - requires GS_EXISTING_KEYS_FILE

# Get key count from discovered keys
# Usage: count=$(_gs_get_key_count)
# Returns: number of keys on stdout
_gs_get_key_count() {
	if [ -n "$GS_EXISTING_KEYS_FILE" ] && [ -f "$GS_EXISTING_KEYS_FILE" ]; then
		grep -c . "$GS_EXISTING_KEYS_FILE" 2>/dev/null || echo "0"
	else
		echo "0"
	fi
}
