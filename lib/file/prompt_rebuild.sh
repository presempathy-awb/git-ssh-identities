#!/bin/sh
# lib/file/prompt_rebuild.sh - Prompt user to rebuild if source files are newer (POSIX-compliant)
# Sourced by git-setup.sh - requires check_needs_rebuild.sh, prompt_yn.sh, print_warn.sh, print_info.sh

# Check if rebuild is needed and prompt user
# Usage: _gs_prompt_rebuild "$compiled_lib" "$lib_dir" "$rebuild_script"
# Args:
#   $1 - Path to compiled library file
#   $2 - Path to library source directory
#   $3 - Path to rebuild script
# Returns: 0 on success, 1 on error, 2 if rebuild succeeded (caller should re-source)
_gs_prompt_rebuild() {
	_compiled="$1"
	_lib_dir="$2"
	_rebuild_script="$3"

	# Validate inputs
	[ -z "${_compiled}" ] && return 1
	[ -z "${_lib_dir}" ] && return 1
	[ -z "${_rebuild_script}" ] && return 1
	[ ! -f "${_rebuild_script}" ] && return 1

	# Check if rebuild is needed
	if _gs_check_needs_rebuild "${_compiled}" "${_lib_dir}"; then
		_gs_print_warn "Source .sh files are newer than compiled library"
		_gs_print_info "Compiled library may be out of date"
		echo ""

		if _gs_prompt_yn "Run rebuild.sh to recompile libraries?"; then
			_gs_print_info "Running rebuild script..."
			echo ""

			# Run rebuild script
			if (cd "$(dirname "${_rebuild_script}")" && ./rebuild.sh); then
				_gs_print_success "Rebuild completed successfully"
				_gs_print_info "Reloading compiled libraries..."
				echo ""
				return 2 # Signal caller to re-source
			else
				_gs_print_error "Rebuild failed"
				_gs_print_warn "Continuing with existing compiled library..."
				echo ""
			fi
		else
			_gs_print_info "Continuing with existing compiled library..."
			echo ""
		fi
	fi

	return 0
}
