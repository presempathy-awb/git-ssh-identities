#!/bin/sh
# lib/core/remove_identity_state.sh - Remove identity state from state file (POSIX-compliant)
# Sourced by git-setup.sh - requires GIT_SETUP_STATE_FILE, GIT_SETUP_DRY_RUN
# Required functions: _gs_print_dry, _gs_print_error, _gs_mktemp_tracked

# Remove identity state from state file
# Usage: _gs_remove_identity_state "context"
_gs_remove_identity_state() {
	_context="$1"

	if [ ! -f "$GIT_SETUP_STATE_FILE" ]; then
		return 0
	fi

	if [ "${GIT_SETUP_DRY_RUN:-false}" = "true" ]; then
		_gs_print_dry "Would remove identity state for '$_context'"
		return 0
	fi

	_temp_file=$(_gs_mktemp_tracked) || { _gs_print_error "Failed to create temp file"; return 1; }
	[ -z "${_temp_file}" ] && return 1
	grep -v "^context=$_context " "$GIT_SETUP_STATE_FILE" >"$_temp_file" || true
	if ! mv "$_temp_file" "$GIT_SETUP_STATE_FILE"; then
		_gs_print_error "Failed to update state file"
		return 1
	fi
}
