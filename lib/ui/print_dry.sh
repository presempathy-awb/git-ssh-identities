#!/bin/sh
# lib/ui/print_dry.sh - Print dry-run message (POSIX-compliant)
# Sourced by git-setup.sh - requires colors.sh and log_info.sh

# Print a dry-run message
# Usage: _gs_print_dry "text"
_gs_print_dry() {
	_text="$1"
	if [ "${GIT_SETUP_USE_COLOR:-true}" = "true" ]; then
		printf "⚡ ${_COLOR_MAGENTA}[DRY-RUN] %s${_COLOR_RESET}\n" "$_text"
	else
		printf "[DRY-RUN] %s\n" "$_text"
	fi
	_gs_log_info "[DRY-RUN] $_text"
}
