#!/bin/sh
# lib/ui/print_header.sh - Print section header (POSIX-compliant)
# Sourced by git-setup.sh - requires colors.sh and log_info.sh

# Print a section header
# Usage: _gs_print_header "text"
_gs_print_header() {
	_text="$1"
	if [ "${GIT_SETUP_USE_COLOR:-true}" = "true" ]; then
		printf "\n${_COLOR_CYAN}══════════════════════════════════════════════════════════════${_COLOR_RESET}\n"
		printf "${_COLOR_CYAN}  %s${_COLOR_RESET}\n" "$_text"
		printf "${_COLOR_CYAN}══════════════════════════════════════════════════════════════${_COLOR_RESET}\n\n"
	else
		printf "\n================================================================\n"
		printf "  %s\n" "$_text"
		printf "================================================================\n\n"
	fi
	_gs_log_info "=== $_text ==="
}
