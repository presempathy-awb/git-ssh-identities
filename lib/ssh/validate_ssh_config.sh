#!/bin/sh
# lib/ssh/validate_ssh_config.sh - Validate SSH config syntax (POSIX-compliant)
# Sourced by git-setup.sh
# Required functions: _gs_print_error, _gs_print_info

# Validate SSH config syntax
# Usage: if _gs_validate_ssh_config; then ...
# Returns: 0 if valid, 1 if errors detected
_gs_validate_ssh_config() {
	# Validate SSH config syntax using ssh -G
	if ! ssh -G github.com >/dev/null 2>&1; then
		_gs_print_error "SSH config syntax error detected"
		_gs_print_info "Run: ssh -G github.com  to see detailed errors"
		return 1
	fi
	return 0
}
