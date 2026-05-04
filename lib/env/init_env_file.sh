#!/bin/sh
# lib/env/init_env_file.sh - Initialize ENV file if it doesn't exist (POSIX-compliant)
# Sourced by git-setup.sh - requires GIT_SETUP_ENV_FILE
# Required functions: _gs_dirname

# Initialize ENV file if it doesn't exist
# Usage: _gs_init_env_file "/path/to/.env"
# Returns 0 on success, 1 on failure
_gs_init_env_file() {
	_env_file="${1:-${GIT_SETUP_ENV_FILE}}"

	[ -z "${_env_file}" ] && return 1

	# Create parent directory if needed
	_env_dir=$(_gs_dirname "${_env_file}")
	if ! mkdir -p "${_env_dir}" 2>/dev/null; then
		return 1
	fi

	# Create file if it doesn't exist
	if [ ! -f "${_env_file}" ]; then
		if ! touch "${_env_file}" 2>/dev/null; then
			return 1
		fi
		chmod 600 "${_env_file}" 2>/dev/null || true
	fi

	return 0
}
