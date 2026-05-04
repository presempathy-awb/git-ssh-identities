#!/bin/sh
# lib/modes/run_diagnostics.sh - Run comprehensive diagnostics (POSIX sh)
#
# Required variables (set by main script):
#   GIT_SETUP_SSH_DIR     - Path to SSH directory
#   GIT_SETUP_SSH_CONFIG  - Path to SSH config file
#   GIT_SETUP_STATE_FILE  - Path to identity state file
#
# Required functions from other lib files:
#   _gs_print_header, _gs_print_warn, _gs_print_success, _gs_print_info, _gs_print_error
#   _gs_get_file_perms, _gs_get_all_contexts

# Source guard - only load once
case "${_GS_SOURCED_LIBS-}" in
*:run_diagnostics:*) return 0 2>/dev/null || exit 0 ;;
esac
_GS_SOURCED_LIBS="${_GS_SOURCED_LIBS-}:run_diagnostics:"

# Run comprehensive diagnostics
# Usage: _gs_run_diagnostics
_gs_run_diagnostics() {
	_ssh_dir="${GIT_SETUP_SSH_DIR:-${HOME}/.ssh}"
	_ssh_config="${GIT_SETUP_SSH_CONFIG:-${HOME}/.ssh/config}"

	_gs_print_header "Running Diagnostics"

	_issues=0

	# Check SSH directory permissions
	printf 'Checking SSH directory permissions...\n'
	_ssh_perms=$(_gs_get_file_perms "${_ssh_dir}")
	if [ "${_ssh_perms}" != "700" ]; then
		_gs_print_warn "  ~/.ssh should be 700, is ${_ssh_perms}"
		_issues=$((_issues + 1))
	else
		_gs_print_success "  ~/.ssh permissions: OK (700)"
	fi

	# Check SSH config permissions
	if [ -f "${_ssh_config}" ]; then
		_config_perms=$(_gs_get_file_perms "${_ssh_config}")
		if [ "${_config_perms}" != "600" ]; then
			_gs_print_warn "  ~/.ssh/config should be 600, is ${_config_perms}"
			_issues=$((_issues + 1))
		else
			_gs_print_success "  ~/.ssh/config permissions: OK (600)"
		fi
	fi

	# Check SSH agent
	printf '\n'
	printf 'Checking SSH agent...\n'
	if ssh-add -l >/dev/null 2>&1; then
		_loaded_keys=$(ssh-add -l | wc -l | tr -d ' ')
		_gs_print_success "  SSH agent running with ${_loaded_keys} key(s) loaded"
	else
		_gs_print_warn "  SSH agent not running or no keys loaded"
		printf '  Fix: eval "$(ssh-agent -s)" && ssh-add ~/.ssh/your_key\n'
		_issues=$((_issues + 1))
	fi

	# Check for private key permissions
	printf '\n'
	printf 'Checking private key permissions...\n'
	for _key in "${_ssh_dir}"/*; do
		[ ! -f "${_key}" ] && continue

		_key_basename=$(basename "${_key}")

		# Skip non-key files
		case "${_key_basename}" in
		*.pub | config | known_hosts* | allowed_signers | authorized_keys | .*) continue ;;
		esac

		# Skip if no corresponding .pub file (not a key pair)
		[ ! -f "${_key}.pub" ] && continue

		_key_perms=$(_gs_get_file_perms "${_key}")
		if [ "${_key_perms}" != "600" ]; then
			_gs_print_warn "  ${_key_basename} should be 600, is ${_key_perms}"
			_issues=$((_issues + 1))
		else
			_gs_print_success "  ${_key_basename}: OK (600)"
		fi
	done

	# Check identity SSH setup (post-wizard: every identity has config block + key files)
	_state_file="${GIT_SETUP_STATE_FILE:-${HOME}/.ssh/.git-ssh-identities.json}"
	_has_identities=false
	[ -f "${_state_file}" ] && [ -s "${_state_file}" ] && _has_identities=true
	# If no identities, skip signing/includes checks so we don't show "not set" / "0 entries" as if they were issues
	if [ "${_has_identities}" = "false" ]; then
		printf '\n'
		_gs_print_info "Git signing and conditional includes: N/A (no identities configured yet)"
	fi
	if [ -f "${_state_file}" ] && [ -s "${_state_file}" ]; then
		# Check git signing setup (only when we have identities)
		printf '\n'
		printf 'Checking git commit signing...\n'
		_gs_show_signing_format_status
		if [ -f "${_ssh_dir}/allowed_signers" ]; then
			_signer_count=$(wc -l <"${_ssh_dir}/allowed_signers" | tr -d ' ')
			_gs_print_success "  Allowed signers file: ${_signer_count} entries"
		else
			_gs_print_info "  No allowed_signers file (commit verification won't work)"
		fi
		printf '\n'
		printf 'Checking identity SSH setup (post-wizard)...\n'
		_all_contexts=$(_gs_get_all_contexts)
		_old_ifs="${IFS}"
		IFS='
'
		for _ctx in ${_all_contexts}; do
			[ -z "${_ctx}" ] && continue
			_ctx_ok=true
			# SSH config must have ANDZSH block for this context
			if ! grep -q "# GIT_IDENTITIES:${_ctx}:START" "${_ssh_config}" 2>/dev/null; then
				_gs_print_warn "  Identity '${_ctx}': missing SSH config block (run wizard to fix)"
				_issues=$((_issues + 1))
				_ctx_ok=false
			fi
			# Key path from state: context=X key=Y ...
			_state_line=$(grep "^context=${_ctx} " "${_state_file}" 2>/dev/null | head -n 1) || true
			if [ -n "${_state_line}" ]; then
				_key_path=$(echo "${_state_line}" | sed 's/.* key=\([^ ]*\).*/\1/')
				if [ -n "${_key_path}" ] && [ "${_key_path}" != "${_state_line}" ]; then
					# Expand ~ if present
					case "${_key_path}" in
					"~/"*) _key_path="${HOME}/${_key_path#\~/}" ;;
					"~") _key_path="${HOME}" ;;
					esac
					if [ ! -f "${_key_path}" ]; then
						_gs_print_warn "  Identity '${_ctx}': key file missing: ${_key_path}"
						_issues=$((_issues + 1))
						_ctx_ok=false
					elif [ ! -f "${_key_path}.pub" ]; then
						_gs_print_warn "  Identity '${_ctx}': public key missing: ${_key_path}.pub"
						_issues=$((_issues + 1))
						_ctx_ok=false
					fi
				fi
			fi
			if [ "${_ctx_ok}" = "true" ] && [ -n "${_state_line}" ]; then
				_gs_print_success "  Identity '${_ctx}': SSH config and key files OK"
				# Check git signing for this identity
				_cfg="${HOME}/.gitconfig-${_ctx}"
				_email=$(echo "${_state_line}" | sed 's/.* email=\([^ ]*\).*/\1/')
				[ "${_email}" = "${_state_line}" ] && _email=""
				_signing_ok=true
				if [ ! -f "${_cfg}" ] || [ -z "$(git config -f "${_cfg}" user.signingkey 2>/dev/null)" ] || [ "$(git config -f "${_cfg}" commit.gpgsign 2>/dev/null)" != "true" ]; then
					_signing_ok=false
				fi
				if [ "${_signing_ok}" = "true" ] && [ -n "${_email}" ] && [ -f "${_ssh_dir}/allowed_signers" ]; then
					grep -q "^${_email} " "${_ssh_dir}/allowed_signers" 2>/dev/null || _signing_ok=false
				elif [ -n "${_email}" ]; then
					_signing_ok=false
				fi
				if [ "${_signing_ok}" = "false" ]; then
					_gs_print_warn "  Identity '${_ctx}': git signing misconfigured (run wizard to fix)"
					_issues=$((_issues + 1))
				fi
				# Check conditional include in ~/.gitconfig for this identity's code dir (skip when dir is empty or bogus)
				_dir=$(echo "${_state_line}" | sed 's/.* dir=\([^ ]*\).*/\1/')
				[ "${_dir}" = "${_state_line}" ] && _dir=""
				if [ -n "${_dir}" ] && [ "${_dir}" != "default" ]; then
					case "${_dir}" in "~/"*) _dir_exp="${HOME}/${_dir#\~/}" ;; "~") _dir_exp="${HOME}" ;; *) _dir_exp="${_dir}" ;; esac
					case "${_dir_exp}" in */) ;; *) _dir_exp="${_dir_exp}/" ;; esac
					_has_include=$(git config --global --get "includeIf.gitdir:${_dir_exp}.path" 2>/dev/null) || true
					if [ -z "${_has_include}" ] || [ "${_has_include}" != "${HOME}/.gitconfig-${_ctx}" ]; then
						_gs_print_warn "  Identity '${_ctx}': missing conditional include in ~/.gitconfig (run wizard to fix)"
						_issues=$((_issues + 1))
					fi
				fi
			fi
		done
		IFS="${_old_ifs}"
	fi

	# Check known_hosts for GitHub (wizard sets this)
	printf '\n'
	printf 'Checking GitHub known_hosts...\n'
	if [ -f "${_ssh_dir}/known_hosts" ] && grep -q "github.com" "${_ssh_dir}/known_hosts" 2>/dev/null; then
		_gs_print_success "  github.com in known_hosts"
	else
		_gs_print_warn "  github.com not in known_hosts (wizard adds this)"
		_issues=$((_issues + 1))
	fi

	# Check for common issues
	printf '\n'
	printf 'Checking for common issues...\n'

	if grep -q "Host \*" "${_ssh_config}" 2>/dev/null; then
		if grep -A5 "Host \*" "${_ssh_config}" | grep -q "IdentitiesOnly yes"; then
			_gs_print_success "  IdentitiesOnly is set globally"
		else
			_gs_print_warn "  IdentitiesOnly not set - keys may be tried in wrong order"
			_issues=$((_issues + 1))
		fi
	fi

	# Check SSH key age
	printf '\n'
	printf 'Checking SSH key ages...\n'
	_now=$(date +%s)
	_one_year=$((365 * 24 * 60 * 60))
	_two_years=$((2 * _one_year))

	for _key in "${_ssh_dir}"/*; do
		[ ! -f "${_key}" ] && continue

		_key_basename=$(basename "${_key}")

		# Skip non-key files
		case "${_key_basename}" in
		*.pub | config | known_hosts* | allowed_signers | authorized_keys | .*) continue ;;
		esac

		# Check if this is a private key (has corresponding .pub file)
		[ ! -f "${_key}.pub" ] && continue

		# Get key creation time (use mtime as approximation)
		_key_mtime=""
		if stat --version >/dev/null 2>&1; then
			_key_mtime=$(stat -c %Y "${_key}" 2>/dev/null)
		else
			_key_mtime=$(stat -f %m "${_key}" 2>/dev/null)
		fi

		if [ -n "${_key_mtime}" ]; then
			_age=$((_now - _key_mtime))
			_age_years=$((_age / _one_year))
			_age_days=$((_age / 86400))

			if [ "${_age}" -gt "${_two_years}" ]; then
				_gs_print_warn "  ${_key_basename}: ${_age_years}+ years old - consider rotating!"
				_issues=$((_issues + 1))
			elif [ "${_age}" -gt "${_one_year}" ]; then
				_gs_print_warn "  ${_key_basename}: ${_age_years}+ years old - rotation recommended"
			else
				_gs_print_success "  ${_key_basename}: ~${_age_days} days old"
			fi
		fi
	done

	# Check for orphaned gitconfig includes (only when we have identities)
	if [ "${_has_identities}" = "true" ]; then
		printf '\n'
		printf 'Checking for orphaned gitconfig includes...\n'
		_includes=$(git config --global --get-regexp '^includeIf\..*\.path$' 2>/dev/null) || true

		if [ -n "${_includes}" ]; then
			_orphaned=0
			echo "${_includes}" | while IFS= read -r _line; do
				[ -z "${_line}" ] && continue
				_config_path="${_line#* }"
				# Expand ~
				case "${_config_path}" in
				"~/"*) _config_path="${HOME}/${_config_path#\~/}" ;;
				"~") _config_path="${HOME}" ;;
				esac
				if [ ! -f "${_config_path}" ]; then
					_gs_print_warn "  Orphaned include: ${_config_path}"
					# Can't increment _orphaned in subshell, but we warn anyway
				fi
			done

			# Check count separately
			_orphan_count=$(echo "${_includes}" | while IFS= read -r _line; do
				[ -z "${_line}" ] && continue
				_config_path="${_line#* }"
				case "${_config_path}" in
				"~/"*) _config_path="${HOME}/${_config_path#\~/}" ;;
				"~") _config_path="${HOME}" ;;
				esac
				[ ! -f "${_config_path}" ] && echo "orphan"
			done | wc -l | tr -d ' ')

			if [ "${_orphan_count:-0}" -eq 0 ]; then
				_gs_print_success "  No orphaned includes found"
			else
				_issues=$((_issues + _orphan_count))
				_gs_print_info "  Run --cleanup to remove orphaned includes"
			fi
		else
			_gs_print_warn "  No conditional includes configured (each identity should have one; run wizard to fix)"
			_issues=$((_issues + 1))
		fi
	fi

	# Summary
	printf '\n'
	_GS_LAST_DIAGNOSTICS_ISSUES="${_issues}"
	if [ "${_issues}" -eq 0 ]; then
		_gs_print_success "No issues found!"
		return 0
	else
		_gs_print_warn "Found ${_issues} issue(s) to address"
		printf '\n'
		_gs_print_info "Quick fixes:"
		printf '  • Fix permissions: ./git-setup.sh --fix-permissions\n'
		printf '  • Fix signing or broken identities: ./git-setup.sh --wizard\n'
		printf '  • Clean orphaned includes: ./git-setup.sh --cleanup\n'
		printf '  • Rotate old keys: ./git-setup.sh --rotate\n'
		return 1
	fi
}
