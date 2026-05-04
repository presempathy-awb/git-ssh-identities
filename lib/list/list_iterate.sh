#!/bin/sh
# lib/list/list_iterate.sh - Iterate over colon-separated list (POSIX-compliant)
# Sourced by git-setup.sh

# Iterate over colon-separated list (prints each item on a line)
# Usage: _gs_list_iterate "$list" | while read item; do ... done
_gs_list_iterate() {
	_list="$1"
	if [ -n "${_list}" ]; then
		echo "${_list}" | tr ':' '\n'
	fi
}
