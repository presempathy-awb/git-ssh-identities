#!/bin/sh
# lib/platform/is_windows.sh - Detect Windows platform (POSIX-compliant)
# Sourced by git-setup.sh

# Detect if we're on native Windows (Git Bash, MSYS2, Cygwin)
# Usage: if _gs_is_windows; then ...
# Returns: 0 if Windows, 1 otherwise
_gs_is_windows() {
	_uname_s=""
	_uname_s=$(uname -s 2>/dev/null) || true
	case "${_uname_s}" in
	MINGW* | MSYS* | CYGWIN*)
		return 0
		;;
	*)
		return 1
		;;
	esac
}
