#!/bin/sh
# lib/core/validate_email.sh - Validate email format (basic check) (POSIX-compliant)
# Sourced by git-setup.sh
# Required functions: _gs_print_warn

# Validate email format (basic check)
# Usage: _gs_validate_email "user@example.com"
_gs_validate_email() {
	_email="$1"

	# Basic email validation with case pattern matching
	case "${_email}" in
	*@*.*)
		return 0
		;;
	*)
		_gs_print_warn "Email '${_email}' may not be valid (but continuing anyway)"
		return 1
		;;
	esac
}
