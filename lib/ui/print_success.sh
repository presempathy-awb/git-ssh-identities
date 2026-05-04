#!/bin/sh
# lib/ui/print_success.sh - Print success message (POSIX-compliant)
# Sourced by git-setup.sh - requires colors.sh and log_info.sh

# Print a success message
# Usage: _gs_print_success "text"
_gs_print_success() {
	_text="$1"
	if [ "${GIT_SETUP_USE_COLOR:-true}" = "true" ]; then
		printf "✓ ${_COLOR_GREEN}%s${_COLOR_RESET}\n" "$_text"
	else
		printf "[OK] %s\n" "$_text"
	fi
	_gs_log_info "[SUCCESS] $_text"
}
