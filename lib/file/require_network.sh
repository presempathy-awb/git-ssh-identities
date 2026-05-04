#!/bin/sh
# lib/file/require_network.sh - Check network and print error if offline (POSIX-compliant)
# Sourced by git-setup.sh - requires check_network.sh, print_error.sh, and print_info.sh

# Check network and print error if offline
# Usage: _gs_require_network "uploading SSH key" || return 1
_gs_require_network() {
	_action="${1:-this operation}"

	if ! _gs_check_network 3; then
		_gs_print_error "Network unavailable - cannot proceed with ${_action}"
		_gs_print_info "Check your internet connection and try again"
		return 1
	fi
	return 0
}
