#!/bin/sh
# lib/list/list_env_vars.sh - List all variables in the ENV file (POSIX-compliant)
# Sourced by git-setup.sh - requires GIT_SETUP_ENV_FILE

# List all variables in the ENV file
# Usage: _gs_list_env_vars
_gs_list_env_vars() {
	_env_file="${GIT_SETUP_ENV_FILE-}"

	[ -z "${_env_file}" ] && return 1
	[ ! -f "${_env_file}" ] && return 1

	grep -E '^[A-Za-z_][A-Za-z0-9_]*=' "${_env_file}" 2>/dev/null | cut -d'=' -f1
}
