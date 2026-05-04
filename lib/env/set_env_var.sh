#!/bin/sh
# lib/env/set_env_var.sh - Set a variable in the ENV file (POSIX-compliant)
# Sourced by git-setup.sh - requires GIT_SETUP_ENV_FILE, GIT_SETUP_DRY_RUN
# Required functions: _gs_print_dry, _gs_sed_inplace

# Set a variable in the ENV file
# Usage: _gs_set_env_var "VAR_NAME" "value"
# Returns: 0 on success, 1 on failure
_gs_set_env_var() {
	_var_name="$1"
	_var_value="$2"
	_env_file="${GIT_SETUP_ENV_FILE-}"
	_dry_run="${GIT_SETUP_DRY_RUN:-false}"

	# Validate inputs
	[ -z "${_var_name}" ] && return 1
	[ -z "${_env_file}" ] && return 1

	if [ "${_dry_run}" = "true" ]; then
		_gs_print_dry "Would save ${_var_name} to ${_env_file}"
		return 0
	fi

	# Remove existing entry if present
	if [ -f "${_env_file}" ] && grep -q "^${_var_name}=" "${_env_file}" 2>/dev/null; then
		_gs_sed_inplace "/^${_var_name}=/d" "${_env_file}" || return 1
	fi

	echo "${_var_name}=\"${_var_value}\"" >>"${_env_file}" || return 1
	return 0
}
