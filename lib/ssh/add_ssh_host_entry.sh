#!/bin/sh
# lib/ssh/add_ssh_host_entry.sh - Add SSH host entry for a context (POSIX-compliant)
# Sourced by git-setup.sh - requires GIT_SETUP_SSH_CONFIG, GIT_SETUP_DRY_RUN
# Required functions: _gs_print_dry, _gs_print_success, _gs_print_error, _gs_sed_inplace

# Add SSH host entry for a context
# Usage: _gs_add_ssh_host_entry "context" "/path/to/key" "true|false"
# Returns: 0 on success, 1 on failure
_gs_add_ssh_host_entry() {
	_context="$1"
	_key_path="$2"
	_is_default="$3"
	_ssh_config="${GIT_SETUP_SSH_CONFIG:-$HOME/.ssh/config}"
	_dry_run="${GIT_SETUP_DRY_RUN:-false}"

	# Validate inputs
	[ -z "${_context}" ] && return 1
	[ -z "${_key_path}" ] && return 1
	[ -z "${_is_default}" ] && return 1

	_marker="# GIT_IDENTITIES:${_context}:START"
	_marker_end="# GIT_IDENTITIES:${_context}:END"

	if [ "$_dry_run" = "true" ]; then
		if [ "$_is_default" = "true" ]; then
			_gs_print_dry "Would add SSH host entry: github.com -> $_key_path"
		else
			_gs_print_dry "Would add SSH host entry: github-${_context} -> $_key_path"
		fi
		return 0
	fi

	# Remove existing entry for this context if present
	if grep -q "$_marker" "$_ssh_config" 2>/dev/null; then
		_gs_sed_inplace "/$_marker/,/$_marker_end/d" "$_ssh_config" || return 1
	fi

	if [ "$_is_default" = "true" ]; then
		_host_alias="github.com"
		_usage_hint="DEFAULT: Use git@github.com:user/repo.git"
	else
		_host_alias="github-${_context}"
		_usage_hint="Use: git@github-${_context}:user/repo.git"
	fi

	cat >>"$_ssh_config" <<HOSTENTRY

$_marker
# GitHub - $_context context
# $_usage_hint
Host $_host_alias
    HostName github.com
    User git
    IdentityFile $_key_path
    # Prefer this key, don't try others
    IdentitiesOnly yes
$_marker_end
HOSTENTRY
	if [ $? -ne 0 ]; then
		_gs_print_error "Failed to add SSH config entry for '$_context'"
		return 1
	fi

	_gs_print_success "Added SSH config entry for '$_context' (Host: $_host_alias)"
	return 0
}
