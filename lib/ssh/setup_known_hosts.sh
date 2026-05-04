#!/bin/sh
# lib/ssh/setup_known_hosts.sh - Setup GitHub's SSH host keys (POSIX-compliant)
# Sourced by git-setup.sh - requires GIT_SETUP_SSH_DIR, GIT_SETUP_DRY_RUN
# Required functions: _gs_print_info, _gs_print_warn, _gs_print_success, _gs_print_dry, _gs_create_backup, _gs_mktemp_tracked

# Setup GitHub's SSH host keys in known_hosts
# Usage: _gs_setup_known_hosts
# Returns: 0 on success, 1 on failure (non-fatal - user will see prompts on first connection)
_gs_setup_known_hosts() {
	_ssh_dir="${GIT_SETUP_SSH_DIR:-$HOME/.ssh}"
	_dry_run="${GIT_SETUP_DRY_RUN:-false}"
	_known_hosts="$_ssh_dir/known_hosts"

	if [ "$_dry_run" = "true" ]; then
		_gs_print_dry "Would add GitHub's SSH host keys to $_known_hosts"
		return 0
	fi

	_gs_print_info "Adding GitHub's SSH host keys to known_hosts..."

	# Backup existing known_hosts
	[ -f "$_known_hosts" ] && _gs_create_backup "$_known_hosts" "known_hosts"

	# Fetch GitHub's current SSH host keys
	_temp_keys=$(_gs_mktemp_tracked) || { _gs_print_warn "Failed to create temp file"; return 0; }
	[ -z "${_temp_keys}" ] && return 0

	if ! ssh-keyscan -t ed25519,ecdsa,rsa github.com >"$_temp_keys" 2>/dev/null; then
		_gs_print_warn "Could not fetch GitHub SSH keys via ssh-keyscan"
		_gs_print_info "You may see 'authenticity of host' prompts on first connection"
		return 0
	fi

	# Check if keys already exist in known_hosts
	_added=0
	while IFS= read -r _key; do
		[ -z "$_key" ] && continue
		case "$_key" in
		"#"*) continue ;;
		esac

		# Extract the key portion for comparison
		_key_content=$(echo "$_key" | awk '{print $2, $3}') || _key_content=""

		if ! grep -q "$_key_content" "$_known_hosts" 2>/dev/null; then
			echo "$_key" >>"$_known_hosts"
			_added=$((_added + 1))
		fi
	done <"$_temp_keys"

	if [ "$_added" -gt 0 ]; then
		_gs_print_success "Added $_added GitHub SSH host key(s) to known_hosts"
	else
		_gs_print_info "GitHub SSH host keys already present in known_hosts"
	fi

	# Ensure proper permissions
	chmod 644 "$_known_hosts" 2>/dev/null || return 1
	return 0
}
