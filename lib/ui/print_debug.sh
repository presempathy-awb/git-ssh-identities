#!/bin/sh
# lib/ui/print_debug.sh - Print debug message (POSIX-compliant)
# Sourced by git-setup.sh - requires colors.sh and log_info.sh

# Print a debug message (only if DEBUG=1)
# Usage: _gs_print_debug "text"
_gs_print_debug() {
	_text="$1"
	if [ "${DEBUG-}" = "1" ]; then
		if [ "${GIT_SETUP_USE_COLOR:-true}" = "true" ]; then
			printf "🔍 ${_COLOR_GRAY}[DEBUG] %s${_COLOR_RESET}\n" "$_text"
		else
			printf "[DEBUG] %s\n" "$_text"
		fi
	fi
	_gs_log_info "[DEBUG] $_text"
}
