#!/bin/sh
# lib/list/list_count.sh - Get count of items in colon-separated list (POSIX-compliant)
# Sourced by git-setup.sh

# Get count of items in colon-separated list
# Usage: count=$(_gs_list_count "$list")
_gs_list_count() {
	_list="$1"
	if [ -z "${_list}" ]; then
		echo 0
	else
		echo "${_list}" | tr ':' '\n' | grep -c . 2>/dev/null || echo "0"
	fi
}
