#!/bin/sh
# lib/file/cleanup_temp_files.sh - Cleanup tracked temp files (POSIX-compliant)
# Sourced by git-setup.sh - requires _GS_TEMP_FILES global variable

# Source guard - only load once
case "${_GS_SOURCED_LIBS-}" in
*:cleanup_temp_files:*) return 0 2>/dev/null || exit 0 ;;
esac
_GS_SOURCED_LIBS="${_GS_SOURCED_LIBS-}:cleanup_temp_files:"

# Cleanup function for temp files
# Usage: _gs_cleanup_temp_files
# Should be called in trap on EXIT INT TERM
_gs_cleanup_temp_files() {
	# Cleanup from file list (persistent across subshells)
	_list_file="${TMPDIR:-/tmp}/.gs_temp_files_$$"
	if [ -f "${_list_file}" ]; then
		while IFS= read -r _f; do
			[ -z "${_f}" ] && continue
			if [ -d "${_f}" ]; then
				rm -rf "${_f}" 2>/dev/null || true
			elif [ -f "${_f}" ]; then
				rm -f "${_f}" 2>/dev/null || true
			fi
		done <"${_list_file}"
		rm -f "${_list_file}" 2>/dev/null || true
	fi

	# Also cleanup from variable (for backwards compatibility)
	if [ -n "${_GS_TEMP_FILES}" ]; then
		# Save and restore IFS
		_old_ifs="${IFS-}"
		IFS=':'
		for _f in ${_GS_TEMP_FILES}; do
			[ -z "${_f}" ] && continue
			if [ -d "${_f}" ]; then
				rm -rf "${_f}" 2>/dev/null || true
			elif [ -f "${_f}" ]; then
				rm -f "${_f}" 2>/dev/null || true
			fi
		done
		IFS="${_old_ifs}"
	fi
}
