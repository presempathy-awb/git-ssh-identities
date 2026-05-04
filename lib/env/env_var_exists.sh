#!/bin/sh
# lib/env/env_var_exists.sh - Check if a variable exists in the ENV file (POSIX-compliant)
# Sourced by git-setup.sh - requires GIT_SETUP_ENV_FILE

# Check if a variable exists in the ENV file
# Usage: if _gs_env_var_exists "VAR_NAME"; then ...
_gs_env_var_exists() {
	_var_name="$1"
	_env_file="${GIT_SETUP_ENV_FILE-}"

	[ -z "${_env_file}" ] && return 1
	[ ! -f "${_env_file}" ] && return 1

	grep -q "^${_var_name}=" "${_env_file}" 2>/dev/null
}
