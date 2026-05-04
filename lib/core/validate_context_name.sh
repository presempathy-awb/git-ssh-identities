#!/bin/sh
# lib/core/validate_context_name.sh - Validate context name follows rules (POSIX-compliant)
# Sourced by git-setup.sh
# Required functions: _gs_print_error

# Validate context name follows rules
# Usage: if _gs_validate_context_name "work"; then ...
_gs_validate_context_name() {
	_name="$1"

	# Check starts with letter and contains only valid chars
	# POSIX doesn't have regex in test, use case and grep
	case "${_name}" in
	[a-zA-Z]*)
		# Check rest contains only valid characters
		if echo "${_name}" | grep -qE '^[a-zA-Z][a-zA-Z0-9_-]*$'; then
			: # valid
		else
			_gs_print_error "Invalid context name: '${_name}'"
			_gs_print_error "Must start with letter, contain only letters, numbers, hyphens, underscores"
			return 1
		fi
		;;
	*)
		_gs_print_error "Invalid context name: '${_name}'"
		_gs_print_error "Must start with letter, contain only letters, numbers, hyphens, underscores"
		return 1
		;;
	esac

	# Check length
	_len=$(printf "%s" "${_name}" | wc -c | tr -d ' ')
	if [ "${_len}" -gt 32 ]; then
		_gs_print_error "Context name too long (max 32 characters)"
		return 1
	fi

	return 0
}
