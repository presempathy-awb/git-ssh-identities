#!/bin/sh
# lib/list/list_add.sh - Add item to colon-separated list (POSIX-compliant)
# Sourced by git-setup.sh

# Add item to colon-separated list
# Usage: list=$(_gs_list_add "$list" "item")
_gs_list_add() {
	_list="$1"
	_item="$2"
	if [ -z "${_list}" ]; then
		echo "${_item}"
	else
		echo "${_list}:${_item}"
	fi
}
