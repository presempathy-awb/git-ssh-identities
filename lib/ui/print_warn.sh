#!/bin/sh
# lib/ui/print_warn.sh - Print warning message (POSIX-compliant)
# Sourced by git-setup.sh - requires colors.sh and log_warn.sh

# Print a warning message
# Usage: _gs_print_warn "text"
_gs_print_warn() {
	_text="$1"
	if [ "${GIT_SETUP_USE_COLOR:-true}" = "true" ]; then
		printf "⚠ ${_COLOR_YELLOW}%s${_COLOR_RESET}\n" "$_text"
	else
		printf "[WARN] %s\n" "$_text"
	fi
	_gs_log_warn "$_text"
}
