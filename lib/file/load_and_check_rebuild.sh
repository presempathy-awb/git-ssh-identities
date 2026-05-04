#!/bin/sh
# lib/file/load_and_check_rebuild.sh - Check for rebuild and reload if needed (POSIX-compliant)
# Sourced by git-setup.sh - requires prompt_rebuild.sh, print_success.sh

# Check if rebuild is needed and reload library if rebuilt
# Must be called AFTER initial library load
# Usage: _gs_load_and_check_rebuild "$compiled_lib" "$lib_dir" "$rebuild_script"
# Args:
#   $1 - Path to compiled library file
#   $2 - Path to library source directory
#   $3 - Path to rebuild script
# Returns: 0 on success, 1 on error
_gs_load_and_check_rebuild() {
	_compiled="$1"
	_lib_dir="$2"
	_rebuild_script="$3"

	# Validate inputs
	[ -z "${_compiled}" ] && return 1
	[ -z "${_lib_dir}" ] && return 1
	[ -z "${_rebuild_script}" ] && return 1
	[ ! -f "${_rebuild_script}" ] && return 0 # No rebuild script, just continue

	# Check if rebuild needed and prompt user
	# Capture return code (allow non-zero with || since we use set -eu in main script)
	_rebuild_status=0
	_gs_prompt_rebuild "${_compiled}" "${_lib_dir}" "${_rebuild_script}" || _rebuild_status=$?

	if [ "${_rebuild_status}" -eq 2 ]; then
		# Rebuild succeeded, re-source the updated compiled library
		if . "${_compiled}" 2>/dev/null; then
			_gs_print_success "Updated libraries loaded successfully"
			echo ""
		else
			echo "[ERROR] Failed to reload compiled library" >&2
			return 1
		fi
	fi

	return 0
}
