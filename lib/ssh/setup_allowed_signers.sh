#!/bin/sh
# lib/ssh/setup_allowed_signers.sh - Setup allowed signers for SSH commit signing (POSIX-compliant)
# Sourced by git-setup.sh - requires GIT_SETUP_SSH_DIR, GIT_SETUP_DRY_RUN
# Required functions: _gs_print_dry, _gs_print_success, _gs_sed_inplace

# Setup allowed signers for SSH commit signing
# Usage: _gs_setup_allowed_signers "email@example.com" "/path/to/key"
# Returns: 0 on success (errors are non-fatal)
_gs_setup_allowed_signers() {
	_email="$1"
	_key_path="$2"
	_ssh_dir="${GIT_SETUP_SSH_DIR:-$HOME/.ssh}"
	_dry_run="${GIT_SETUP_DRY_RUN:-false}"
	_signers_file="$_ssh_dir/allowed_signers"

	# Validate inputs
	[ -z "${_email}" ] && return 1
	[ -z "${_key_path}" ] && return 1

	if [ "$_dry_run" = "true" ]; then
		_gs_print_dry "Would add $_email to allowed_signers"
		return 0
	fi

	# Create file if it doesn't exist
	if [ ! -f "$_signers_file" ]; then
		touch "$_signers_file" || return 1
		chmod 644 "$_signers_file" || return 1
	fi

	_pub_key="${_key_path}.pub"
	[ ! -f "$_pub_key" ] && return 0

	_pub_key_content=$(cat "$_pub_key" 2>/dev/null) || return 0

	_signer_entry="$_email $_pub_key_content"

	# Remove old entry for this email if exists
	_gs_sed_inplace "/^$_email /d" "$_signers_file" 2>/dev/null || true

	# Add new entry
	echo "$_signer_entry" >>"$_signers_file" || return 1
	_gs_print_success "Added to allowed_signers: $_email"
	return 0
}
