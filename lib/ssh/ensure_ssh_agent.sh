#!/bin/sh
# lib/ssh/ensure_ssh_agent.sh - Start SSH agent if needed and add keys from state (POSIX-compliant)
# Sourced by git-setup.sh - requires GIT_SETUP_SSH_DIR, GIT_SETUP_STATE_FILE
# Required functions: _gs_print_info, _gs_print_success

# Ensure SSH agent is running and add identity keys from state file
# Usage: _gs_ensure_ssh_agent
# Returns: 0 if agent is running (or was started), 1 if cannot start
_gs_ensure_ssh_agent() {
	_ssh_dir="${GIT_SETUP_SSH_DIR:-$HOME/.ssh}"
	_state_file="${GIT_SETUP_STATE_FILE:-${_ssh_dir}/.git-ssh-identities.json}"
	_quiet="${GIT_SETUP_ENSURE_SSH_QUIET:-false}"

	if ssh-add -l >/dev/null 2>&1; then
		return 0
	fi

	if ! command -v ssh-agent >/dev/null 2>&1; then
		[ "$_quiet" != "true" ] && _gs_print_info "SSH agent not available (ssh-agent not found)"
		return 1
	fi

	eval "$(ssh-agent -s)" >/dev/null 2>&1 || return 1
	export SSH_AUTH_SOCK SSH_AGENT_PID

	if [ "$_quiet" != "true" ]; then
		_gs_print_success "Started SSH agent"
	fi

	# Add keys from state file
	_added=0
	if [ -f "$_state_file" ] && [ -s "$_state_file" ]; then
		while IFS= read -r _line || [ -n "${_line}" ]; do
			[ -z "${_line}" ] && continue
			case "${_line}" in context=*) ;; *) continue ;; esac
			_key_path=$(echo "${_line}" | sed 's/.* key=\([^ ]*\).*/\1/')
			[ -z "${_key_path}" ] && continue
			[ "${_key_path}" = "${_line}" ] && continue
			case "${_key_path}" in
			"~/"*) _key_path="${HOME}/${_key_path#\~/}" ;;
			"~") _key_path="${HOME}" ;;
			esac
			if [ -f "${_key_path}" ]; then
				if ssh-add "${_key_path}" 2>/dev/null; then
					_added=$((_added + 1))
				fi
			fi
		done <"$_state_file"
	fi

	# When no keys loaded yet (no state or state had no valid keys), add discoverable keys from ~/.ssh
	# so diagnostics "no keys loaded" is fixed before the wizard asks "How many identities?"
	if [ -d "$_ssh_dir" ] && ! ssh-add -l >/dev/null 2>&1; then
		for _key in "${_ssh_dir}"/*; do
			[ ! -f "$_key" ] && continue
			_base=$(basename "$_key")
			case "${_base}" in *.pub|config|known_hosts*|allowed_signers|authorized_keys|.*) continue ;; esac
			[ ! -f "${_key}.pub" ] && continue
			if ssh-add "$_key" 2>/dev/null; then
				_added=$((_added + 1))
			fi
		done
	fi

	if [ "$_added" -gt 0 ] && [ "$_quiet" != "true" ]; then
		_gs_print_success "Added ${_added} key(s) to agent"
	fi
	return 0
}
