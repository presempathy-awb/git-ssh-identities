#!/bin/sh
# lib/file/check_needs_rebuild.sh - Check if source files are newer than compiled library (POSIX-compliant)
# Sourced by git-setup.sh - requires get_file_mtime.sh

# Check if any .sh source files are newer than the compiled library
# Usage: if _gs_check_needs_rebuild "$compiled_lib" "$lib_dir"; then ...
# Args:
#   $1 - Path to compiled library file
#   $2 - Path to library source directory
# Returns: 0 if rebuild needed, 1 if not needed or on error
_gs_check_needs_rebuild() {
	_compiled="$1"
	_lib_dir="$2"

	# Validate inputs
	[ -z "${_compiled}" ] && return 1
	[ -z "${_lib_dir}" ] && return 1
	[ ! -f "${_compiled}" ] && return 0 # Compiled file missing = needs rebuild
	[ ! -d "${_lib_dir}" ] && return 1  # Invalid lib dir

	# Get compiled library mtime
	_compiled_mtime=$(_gs_get_file_mtime "${_compiled}") || return 1
	[ -z "${_compiled_mtime}" ] && return 1

	# Check all .sh files in lib directory (recursively)
	# Use find to be POSIX-compliant
	_needs_rebuild=1 # 1 = false (no rebuild needed)

	# Find all .sh files, excluding the compiled libraries themselves
	find "${_lib_dir}" -type f -name "*.sh" | while IFS= read -r _source_file; do
		# Skip compiled files
		case "${_source_file}" in
		*compiled.sh | *compiled.min.sh) continue ;;
		esac

		# Get source file mtime
		_source_mtime=$(_gs_get_file_mtime "${_source_file}") || continue
		[ -z "${_source_mtime}" ] && continue

		# Compare mtimes: if source is newer than compiled, rebuild needed
		if [ "${_source_mtime}" -gt "${_compiled_mtime}" ]; then
			# Source file is newer - needs rebuild
			echo "1" # Signal rebuild needed
			return 0
		fi
	done | grep -q "1" && return 0 # If any file triggered rebuild

	return 1 # No rebuild needed
}
