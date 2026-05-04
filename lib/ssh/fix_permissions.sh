#!/bin/sh
# lib/ssh/fix_permissions.sh - Fix SSH file permissions (POSIX-compliant)
# Sourced by git-setup.sh - requires GIT_SETUP_SSH_DIR, GIT_SETUP_SSH_CONFIG, GIT_SETUP_DRY_RUN
# Required functions: _gs_print_header, _gs_print_info, _gs_print_success, _gs_print_error, _gs_print_warn, _gs_print_dry, _gs_get_file_perms, _gs_basename

# Fix SSH file permissions
# Usage: _gs_fix_permissions
# Returns: 0 on success, 1 if issues occurred
_gs_fix_permissions() {
	_ssh_dir="${GIT_SETUP_SSH_DIR:-$HOME/.ssh}"
	_ssh_config="${GIT_SETUP_SSH_CONFIG:-$HOME/.ssh/config}"
	_dry_run="${GIT_SETUP_DRY_RUN:-false}"

	_gs_print_header "Fixing SSH File Permissions"

	_fixed=0
	_issues=0

	# Fix ~/.ssh directory
	if [ -d "$_ssh_dir" ]; then
		_dir_perms=$(_gs_get_file_perms "$_ssh_dir")
		if [ "$_dir_perms" != "700" ]; then
			if [ "$_dry_run" = "true" ]; then
				_gs_print_dry "Would fix ~/.ssh directory: $_dir_perms -> 700"
			else
				if chmod 700 "$_ssh_dir" 2>/dev/null; then
					_gs_print_success "Fixed ~/.ssh: $_dir_perms -> 700"
				else
					_gs_print_error "Failed to fix ~/.ssh permissions"
					_issues=$((_issues + 1))
				fi
			fi
			_fixed=$((_fixed + 1))
		else
			_gs_print_info "~/.ssh permissions OK (700)"
		fi
	fi

	# Fix SSH config
	if [ -f "$_ssh_config" ]; then
		_config_perms=$(_gs_get_file_perms "$_ssh_config")
		if [ "$_config_perms" != "600" ]; then
			if [ "$_dry_run" = "true" ]; then
				_gs_print_dry "Would fix ~/.ssh/config: $_config_perms -> 600"
			else
				if chmod 600 "$_ssh_config" 2>/dev/null; then
					_gs_print_success "Fixed ~/.ssh/config: $_config_perms -> 600"
				else
					_gs_print_error "Failed to fix ~/.ssh/config permissions"
					_issues=$((_issues + 1))
				fi
			fi
			_fixed=$((_fixed + 1))
		else
			_gs_print_info "~/.ssh/config permissions OK (600)"
		fi
	fi

	# Fix private keys (files without .pub extension that aren't special files)
	for _key in "$_ssh_dir"/*; do
		[ ! -f "$_key" ] && continue
		case "$_key" in *.pub) continue ;; esac

		_key_basename=$(_gs_basename "$_key")
		case "$_key_basename" in
		config | known_hosts* | allowed_signers | authorized_keys | environment | .*) continue ;;
		esac

		# Check if this looks like a private key (has corresponding .pub file)
		if [ -f "${_key}.pub" ]; then
			_key_perms=$(_gs_get_file_perms "$_key")
			if [ "$_key_perms" != "600" ]; then
				if [ "$_dry_run" = "true" ]; then
					_gs_print_dry "Would fix private key $_key_basename: $_key_perms -> 600"
				else
					if chmod 600 "$_key" 2>/dev/null; then
						_gs_print_success "Fixed $_key_basename: $_key_perms -> 600"
					else
						_gs_print_error "Failed to fix $_key_basename permissions"
						_issues=$((_issues + 1))
					fi
				fi
				_fixed=$((_fixed + 1))
			else
				_gs_print_info "$_key_basename permissions OK (600)"
			fi
		fi
	done

	# Fix public keys
	for _pub_key in "$_ssh_dir"/*.pub; do
		[ ! -f "$_pub_key" ] && continue
		_pub_basename=$(_gs_basename "$_pub_key")
		_pub_perms=$(_gs_get_file_perms "$_pub_key")
		if [ "$_pub_perms" != "644" ]; then
			if [ "$_dry_run" = "true" ]; then
				_gs_print_dry "Would fix public key $_pub_basename: $_pub_perms -> 644"
			else
				if chmod 644 "$_pub_key" 2>/dev/null; then
					_gs_print_success "Fixed $_pub_basename: $_pub_perms -> 644"
				else
					_gs_print_error "Failed to fix $_pub_basename permissions"
					_issues=$((_issues + 1))
				fi
			fi
			_fixed=$((_fixed + 1))
		else
			_gs_print_info "$_pub_basename permissions OK (644)"
		fi
	done

	# Fix known_hosts
	if [ -f "$_ssh_dir/known_hosts" ]; then
		_kh_perms=$(_gs_get_file_perms "$_ssh_dir/known_hosts")
		if [ "$_kh_perms" != "644" ]; then
			if [ "$_dry_run" = "true" ]; then
				_gs_print_dry "Would fix known_hosts: $_kh_perms -> 644"
			else
				if chmod 644 "$_ssh_dir/known_hosts" 2>/dev/null; then
					_gs_print_success "Fixed known_hosts: $_kh_perms -> 644"
				else
					_gs_print_error "Failed to fix known_hosts permissions"
					_issues=$((_issues + 1))
				fi
			fi
			_fixed=$((_fixed + 1))
		else
			_gs_print_info "known_hosts permissions OK (644)"
		fi
	fi

	# Fix allowed_signers
	if [ -f "$_ssh_dir/allowed_signers" ]; then
		_as_perms=$(_gs_get_file_perms "$_ssh_dir/allowed_signers")
		if [ "$_as_perms" != "644" ]; then
			if [ "$_dry_run" = "true" ]; then
				_gs_print_dry "Would fix allowed_signers: $_as_perms -> 644"
			else
				if chmod 644 "$_ssh_dir/allowed_signers" 2>/dev/null; then
					_gs_print_success "Fixed allowed_signers: $_as_perms -> 644"
				else
					_gs_print_error "Failed to fix allowed_signers permissions"
					_issues=$((_issues + 1))
				fi
			fi
			_fixed=$((_fixed + 1))
		else
			_gs_print_info "allowed_signers permissions OK (644)"
		fi
	fi

	printf "\n"
	if [ "$_fixed" -eq 0 ]; then
		_gs_print_success "All SSH file permissions are correct!"
		return 0
	elif [ "$_issues" -gt 0 ]; then
		_gs_print_warn "Fixed $_fixed file(s), but $_issues failed"
		return 1
	else
		_gs_print_success "Fixed permissions on $_fixed file(s)"
		return 0
	fi
}
