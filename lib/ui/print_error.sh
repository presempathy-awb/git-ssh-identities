#!/bin/sh
# lib/ui/print_error.sh - Print error message (POSIX-compliant)
# Sourced by git-setup.sh - requires colors.sh and log_error.sh

# Print an error message
# Usage: _gs_print_error "text"
_gs_print_error() {
	_text="$1"
	if [ "${GIT_SETUP_USE_COLOR:-true}" = "true" ]; then
		printf "✗ ${_COLOR_RED}%s${_COLOR_RESET}\n" "$_text" >&2
	else
		printf "[ERROR] %s\n" "$_text" >&2
	fi
	_gs_log_error "$_text"
}
