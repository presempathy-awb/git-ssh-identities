#!/bin/sh
# lib/env/remove_env_var.sh - Remove a variable from the ENV file (POSIX-compliant)
# Sourced by git-setup.sh - requires GIT_SETUP_ENV_FILE, GIT_SETUP_DRY_RUN
# Required functions: _gs_print_dry, _gs_sed_inplace

# Remove a variable from the ENV file
# Usage: _gs_remove_env_var "VAR_NAME"
# Returns: 0 on success, 1 on failure
_gs_remove_env_var() {
	_var_name="$1"
	_env_file="${GIT_SETUP_ENV_FILE-}"
	_dry_run="${GIT_SETUP_DRY_RUN:-false}"

	# Validate inputs
	[ -z "${_var_name}" ] && return 1
	[ -z "${_env_file}" ] && return 1
	[ ! -f "${_env_file}" ] && return 0 # File doesn't exist, nothing to remove

	if [ "${_dry_run}" = "true" ]; then
		_gs_print_dry "Would remove ${_var_name} from ${_env_file}"
		return 0
	fi

	if grep -q "^${_var_name}=" "${_env_file}" 2>/dev/null; then
		_gs_sed_inplace "/^${_var_name}=/d" "${_env_file}" || return 1
	fi
	return 0
}
