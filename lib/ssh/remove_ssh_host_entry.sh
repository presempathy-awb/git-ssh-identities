#!/bin/sh
# lib/ssh/remove_ssh_host_entry.sh - Remove SSH host entry for a context (POSIX-compliant)
# Sourced by git-setup.sh - requires GIT_SETUP_SSH_CONFIG, GIT_SETUP_DRY_RUN
# Required functions: _gs_print_dry, _gs_print_success, _gs_print_warn, _gs_sed_inplace

# Remove SSH host entry for a context
# Usage: _gs_remove_ssh_host_entry "context"
# Returns: 0 on success (even if entry doesn't exist)
_gs_remove_ssh_host_entry() {
	_context="$1"
	_ssh_config="${GIT_SETUP_SSH_CONFIG:-$HOME/.ssh/config}"
	_dry_run="${GIT_SETUP_DRY_RUN:-false}"
	
	# Validate input
	[ -z "${_context}" ] && return 1
	
	_marker="# GIT_IDENTITIES:${_context}:START"
	_marker_end="# GIT_IDENTITIES:${_context}:END"

	if [ "$_dry_run" = "true" ]; then
		_gs_print_dry "Would remove SSH host entry for '$_context'"
		return 0
	fi

	if [ ! -f "$_ssh_config" ]; then
		_gs_print_warn "SSH config file not found: $_ssh_config"
		return 0
	fi

	if grep -q "$_marker" "$_ssh_config" 2>/dev/null; then
		_gs_sed_inplace "/$_marker/,/$_marker_end/d" "$_ssh_config" || return 1
		_gs_print_success "Removed SSH config entry for '$_context'"
	else
		_gs_print_warn "No SSH config entry found for '$_context'"
	fi
	
	return 0
}
