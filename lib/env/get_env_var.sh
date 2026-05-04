#!/bin/sh
# lib/env/get_env_var.sh - Get a variable value from the ENV file (POSIX-compliant)
# Sourced by git-setup.sh - requires GIT_SETUP_ENV_FILE

# Get a variable value from the ENV file
# Usage: value=$(_gs_get_env_var "VAR_NAME")
# Returns: variable value on stdout, or empty when unset (always exit 0 to avoid set -e)
_gs_get_env_var() {
	_var_name="$1"
	_env_file="${GIT_SETUP_ENV_FILE-}"

	# Validate inputs
	[ -z "${_var_name}" ] && return 0
	[ -z "${_env_file}" ] && return 0
	[ ! -f "${_env_file}" ] && return 0

	grep "^${_var_name}=" "${_env_file}" 2>/dev/null | cut -d'=' -f2- | tr -d '"' | tr -d "'" || true
}
