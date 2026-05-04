#!/bin/sh
# lib/string/remove_ext.sh - Remove extension from filename (POSIX-compliant)
# Sourced by git-setup.sh

# Remove extension from filename (like ${var%.*} in bash)
# Usage: name=$(_gs_remove_ext "file.txt")
_gs_remove_ext() {
	_name="$1"
	case "${_name}" in
	*.*) echo "${_name%.*}" ;;
	*) echo "${_name}" ;;
	esac
}
