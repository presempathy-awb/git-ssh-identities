#!/bin/sh
# lib/ssh/remove_from_allowed_signers.sh - Remove email from allowed signers (POSIX-compliant)
# Sourced by git-setup.sh - requires GIT_SETUP_SSH_DIR, GIT_SETUP_DRY_RUN
# Required functions: _gs_print_dry, _gs_print_success, _gs_sed_inplace

# Remove email from allowed signers
# Usage: _gs_remove_from_allowed_signers "email@example.com"
# Returns: 0 on success (non-fatal if file doesn't exist)
_gs_remove_from_allowed_signers() {
	_email="$1"
	_ssh_dir="${GIT_SETUP_SSH_DIR:-$HOME/.ssh}"
	_dry_run="${GIT_SETUP_DRY_RUN:-false}"
	_signers_file="$_ssh_dir/allowed_signers"

	# Validate input
	[ -z "${_email}" ] && return 1

	if [ "$_dry_run" = "true" ]; then
		_gs_print_dry "Would remove $_email from allowed_signers"
		return 0
	fi

	if [ -f "$_signers_file" ]; then
		_gs_sed_inplace "/^$_email /d" "$_signers_file" 2>/dev/null || true
		_gs_print_success "Removed from allowed_signers: $_email"
	fi
	
	return 0
}
