#!/bin/sh
# lib/file/mktemp_tracked.sh - Create tracked temp file (POSIX-compliant)
# Sourced by git-setup.sh - requires _GS_TEMP_FILES global variable

# Source guard - only load once
case "${_GS_SOURCED_LIBS-}" in
*:mktemp_tracked:*) return 0 2>/dev/null || exit 0 ;;
esac
_GS_SOURCED_LIBS="${_GS_SOURCED_LIBS-}:mktemp_tracked:"

# Temp file list storage
_GS_TEMP_LIST_FILE="${TMPDIR:-/tmp}/.gs_temp_files_$$"

# Create temp file and track it for cleanup
# Usage: tmp_file=$(_gs_mktemp_tracked)
# Returns: path to temp file, or empty on failure (exit 1)
_gs_mktemp_tracked() {
	_tmp=$(mktemp 2>/dev/null) || _tmp=""
	[ -z "${_tmp}" ] && return 1
	# Track in both variable and file (file persists across subshells)
	_GS_TEMP_FILES="${_GS_TEMP_FILES}:${_tmp}"
	echo "${_tmp}" >>"${_GS_TEMP_LIST_FILE}"
	echo "${_tmp}"
}
