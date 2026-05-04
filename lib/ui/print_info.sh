#!/bin/sh
# lib/ui/print_info.sh - Print info message (POSIX-compliant)
# Sourced by git-setup.sh - requires colors.sh and log_info.sh

# Print an info message
# Usage: _gs_print_info "text"
_gs_print_info() {
	_text="$1"
	if [ "${GIT_SETUP_USE_COLOR:-true}" = "true" ]; then
		printf "ℹ ${_COLOR_BLUE}%s${_COLOR_RESET}\n" "$_text"
	else
		printf "[INFO] %s\n" "$_text"
	fi
	_gs_log_info "$_text"
}
