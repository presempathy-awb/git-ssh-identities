#!/bin/sh
# lib/list/list_contains.sh - Check if item is in colon-separated list (POSIX-compliant)
# Sourced by git-setup.sh

# Check if item is in colon-separated list
# Usage: if _gs_list_contains "$list" "item"; then ...
_gs_list_contains() {
	_list="$1"
	_item="$2"
	case ":${_list}:" in
	*":${_item}:"*) return 0 ;;
	*) return 1 ;;
	esac
}
