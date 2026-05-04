#!/bin/sh
# lib/ssh/generate_ssh_key.sh - Generate new Ed25519 SSH key (POSIX-compliant)
# Sourced by git-setup.sh - requires GIT_SETUP_SSH_DIR, GIT_SETUP_DRY_RUN
# Required functions: _gs_print_warn, _gs_print_info, _gs_print_success, _gs_print_error, _gs_print_dry
# Required functions: _gs_prompt_yn, _gs_create_backup, _gs_log_info, _gs_log_error

# Generate a new Ed25519 SSH key
# Usage: key_path=$(_gs_generate_ssh_key "context" "email@example.com")
# Returns: path to private key on stdout, or empty string on failure
_gs_generate_ssh_key() {
	_context="$1"
	_email="$2"
	_ssh_dir="${GIT_SETUP_SSH_DIR:-$HOME/.ssh}"
	_dry_run="${GIT_SETUP_DRY_RUN:-false}"
	_key_path="$_ssh_dir/${_context}_ed25519"

	# Validate inputs
	[ -z "${_context}" ] && return 1
	[ -z "${_email}" ] && return 1

	if [ -f "$_key_path" ]; then
		_gs_print_warn "SSH key already exists: $_key_path"
		if ! _gs_prompt_yn "Regenerate key? (existing key will be backed up)"; then
			echo "$_key_path"
			return 0
		fi
		_gs_create_backup "$_key_path" "key_${_context}"
		_gs_create_backup "${_key_path}.pub" "key_${_context}_pub"
	fi

	if [ "$_dry_run" = "true" ]; then
		_gs_print_dry "Would generate Ed25519 key: $_key_path"
		echo "$_key_path"
		return 0
	fi

	_gs_print_info "Generating Ed25519 key for '$_context'..."

	# Generate with stronger options
	if ! ssh-keygen -t ed25519 -C "$_email" -f "$_key_path" -N "" -a 100; then
		_gs_print_error "Failed to generate SSH key"
		_gs_log_error "ssh-keygen failed for $_context"
		return 1
	fi

	chmod 600 "$_key_path" || return 1
	chmod 644 "${_key_path}.pub" || return 1

	# Add to agent (check if agent is running first)
	if [ -z "$SSH_AUTH_SOCK" ] || ! ssh-add -l >/dev/null 2>&1; then
		eval "$(ssh-agent -s)" >/dev/null 2>&1 || true
	fi
	ssh-add "$_key_path" 2>/dev/null || true

	_gs_print_success "SSH key generated: $_key_path"
	_gs_log_info "Generated SSH key: $_key_path for $_email"
	echo "$_key_path"
}
