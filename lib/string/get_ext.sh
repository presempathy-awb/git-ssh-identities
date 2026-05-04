#!/bin/sh
# lib/string/get_ext.sh - Get file extension (POSIX-compliant)
# Sourced by git-setup.sh

# Get file extension (like ${var##*.} in bash)
# Usage: ext=$(_gs_get_ext "file.txt")
_gs_get_ext() {
	_name="$1"
	case "${_name}" in
	*.*) echo "${_name##*.}" ;;
	*) echo "" ;;
	esac
}
