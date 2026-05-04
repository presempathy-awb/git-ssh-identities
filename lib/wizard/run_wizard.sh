#!/bin/sh
# Run the full interactive setup wizard
# Dependencies: core/print_header, core/print_warn, core/print_error, core/print_info, core/print_dry, core/prompt, core/prompt_yn, core/validate_context_name, core/log_info, ssh/discover_existing_keys, ssh/init_ssh_config, ssh/setup_known_hosts, install/install_dependencies, core/check_network, wizard/setup_identity, wizard/print_wizard_summary

# Usage: _gs_run_wizard
_gs_run_wizard() {
	_ssh_config="${GIT_SETUP_SSH_CONFIG:-$HOME/.ssh/config}"
	_use_color="${GIT_SETUP_USE_COLOR:-true}"
	_dry_run="${GIT_SETUP_DRY_RUN:-false}"

	if [ "${GIT_SETUP_WIZARD_SKIP_HEADER:-0}" != "1" ]; then
		_gs_print_header "Git & SSH Multi-Identity Setup"
	fi

	if [ "$_dry_run" = "true" ]; then
		_gs_print_warn "DRY-RUN MODE: No changes will be made"
		printf '\n'
	fi

	# Check for missing dependencies
	_missing=""
	for _cmd in git ssh-keygen curl; do
		if ! command -v "$_cmd" >/dev/null 2>&1; then
			_missing="${_missing}${_cmd}:"
		fi
	done
	_missing="${_missing%:}" # Remove trailing colon

	if [ -n "$_missing" ]; then
		_missing_display=$(echo "$_missing" | tr ':' ' ')
		_gs_print_warn "Missing required tools: $_missing_display"
		printf '\n'
		if _gs_prompt_yn "Would you like to install them now?"; then
			_gs_install_dependencies
			# Re-check
			_missing=""
			for _cmd in git ssh-keygen curl; do
				if ! command -v "$_cmd" >/dev/null 2>&1; then
					_missing="${_missing}${_cmd}:"
				fi
			done
			_missing="${_missing%:}"
			if [ -n "$_missing" ]; then
				_missing_display=$(echo "$_missing" | tr ':' ' ')
				_gs_print_error "Installation failed. Please install manually: $_missing_display"
				return 1
			fi
		else
			_gs_print_error "Cannot continue without required tools."
			return 1
		fi
	fi

	# Check network connectivity (optional but helpful)
	if ! _gs_check_network; then
		_gs_print_warn "Network connectivity check failed."
		_gs_print_info "GitHub API features may not work without network."
		if ! _gs_prompt_yn "Continue anyway?"; then
			return 1
		fi
	fi

	# Auto-fix: ensure SSH agent running and fix permissions (unless dry-run)
	if [ "$_dry_run" != "true" ]; then
		_gs_ensure_ssh_agent || true
		_gs_fix_permissions >/dev/null 2>&1 || true
	fi

	# If we have state: count good/bad, detect broken and signing-broken, offer to fix before adding new
	_state_file="${GIT_SETUP_STATE_FILE:-$HOME/.ssh/.git-ssh-identities.json}"
	_ssh_dir="${GIT_SETUP_SSH_DIR:-$HOME/.ssh}"
	_broken_contexts=""
	_signing_broken_contexts=""
	_include_missing_contexts=""
	if [ -f "$_state_file" ] && [ -s "$_state_file" ]; then
		_good=0
		_bad=0
		_all_contexts=$(_gs_get_all_contexts)
		# Fallback: state file may have wrong format (e.g. no context= lines); get contexts from SSH
		if [ -z "${_all_contexts}" ] && [ -f "${_ssh_config}" ] && grep -q "# GIT_IDENTITIES:.*:START" "${_ssh_config}" 2>/dev/null; then
			_all_contexts=$(grep "^# GIT_IDENTITIES:" "${_ssh_config}" 2>/dev/null | sed 's/# GIT_IDENTITIES:\([^:]*\):START/\1/' | grep -v "END" || true)
		fi
		_old_ifs="${IFS}"
		IFS='
'
		for _ctx in ${_all_contexts}; do
			[ -z "${_ctx}" ] && continue
			_ctx=$(echo "${_ctx}" | tr -d '\r')
			_ok=true
			if ! grep -q "# GIT_IDENTITIES:${_ctx}:START" "${_ssh_config}" 2>/dev/null; then
				_ok=false
			fi
			_state_line=$(grep "^context=${_ctx} " "${_state_file}" 2>/dev/null | head -n 1) || true
			_key_path=""
			_email=""
			if [ -n "${_state_line}" ]; then
				_key_path=$(echo "${_state_line}" | sed 's/.* key=\([^ ]*\).*/\1/')
				if [ -n "${_key_path}" ] && [ "${_key_path}" != "${_state_line}" ]; then
					case "${_key_path}" in
					"~/"*) _key_path="${HOME}/${_key_path#\~/}" ;; "~") _key_path="${HOME}" ;;
					esac
					[ ! -f "${_key_path}" ] && _ok=false
				fi
				_email=$(echo "${_state_line}" | sed 's/.* email=\([^ ]*\).*/\1/')
				[ "${_email}" = "${_state_line}" ] && _email=""
			else
				# State file has no matching line (e.g. wrong format); get key from SSH, email from .gitconfig-ctx
				if [ -f "${_ssh_config}" ]; then
					_key_path=$(sed -n "/# GIT_IDENTITIES:${_ctx}:START/,/# GIT_IDENTITIES:${_ctx}:END/p" "${_ssh_config}" 2>/dev/null | grep "IdentityFile" | head -n 1 | sed 's/.*IdentityFile[[:space:]]*//' | sed 's/^[[:space:]]*//;s/[[:space:]]*$//') || true
				fi
				case "${_key_path}" in "~/"*) _key_path="${HOME}/${_key_path#\~/}" ;; "~") _key_path="${HOME}" ;; esac
				[ -n "${_key_path}" ] && [ ! -f "${_key_path}" ] && _ok=false
				_cfg_ctx="$HOME/.gitconfig-${_ctx}"
				[ -f "${_cfg_ctx}" ] && _email=$(git config -f "${_cfg_ctx}" user.email 2>/dev/null) || true
				_dir="${HOME}/code/${_ctx}"
			fi
			if [ "${_ok}" = "true" ]; then
				_good=$((_good + 1))
				# Check signing: identity gitconfig and allowed_signers
				_cfg="$HOME/.gitconfig-${_ctx}"
				_signing_ok=true
				if [ ! -f "${_cfg}" ] || [ -z "$(git config -f "${_cfg}" user.signingkey 2>/dev/null)" ] || [ "$(git config -f "${_cfg}" commit.gpgsign 2>/dev/null)" != "true" ]; then
					_signing_ok=false
				fi
				if [ "${_signing_ok}" = "true" ] && [ -n "${_email}" ] && [ -f "${_ssh_dir}/allowed_signers" ]; then
					grep -q "^${_email} " "${_ssh_dir}/allowed_signers" 2>/dev/null || _signing_ok=false
				elif [ "${_signing_ok}" = "true" ] && [ -n "${_email}" ]; then
					_signing_ok=false
				fi
				if [ "${_signing_ok}" = "false" ]; then
					_signing_broken_contexts="${_signing_broken_contexts}${_signing_broken_contexts:+
}${_ctx}"
				fi
				# Check conditional include (directory-based identity) in ~/.gitconfig
				if [ -n "${_state_line}" ]; then
					_dir=$(echo "${_state_line}" | sed 's/.* dir=\([^ ]*\).*/\1/')
					[ "${_dir}" = "${_state_line}" ] && _dir=""
					[ "${_dir}" = "default" ] && _dir=""
				fi
				if [ -n "${_dir}" ]; then
					case "${_dir}" in "~/"*) _dir_exp="${HOME}/${_dir#\~/}" ;; "~") _dir_exp="${HOME}" ;; *) _dir_exp="${_dir}" ;; esac
					case "${_dir_exp}" in */) ;; *) _dir_exp="${_dir_exp}/" ;; esac
					_has_include=$(git config --global --get "includeIf.gitdir:${_dir_exp}.path" 2>/dev/null) || true
					if [ -z "${_has_include}" ] || [ "${_has_include}" != "${HOME}/.gitconfig-${_ctx}" ]; then
						_include_missing_contexts="${_include_missing_contexts}${_include_missing_contexts:+
}${_ctx}"
					fi
				fi
			else
				_bad=$((_bad + 1))
				_broken_contexts="${_broken_contexts}${_broken_contexts:+
}${_ctx}"
			fi
		done
		IFS="${_old_ifs}"

		# Walk through: identities → signing → includes (each if not right) before key addition
		_has_any_issues=false
		[ -n "${_broken_contexts}" ] && _has_any_issues=true
		[ -n "${_signing_broken_contexts}" ] && _has_any_issues=true
		[ -n "${_include_missing_contexts}" ] && _has_any_issues=true

		if [ "${_has_any_issues}" = "true" ]; then
			printf '\n'
			_gs_print_info "We'll walk through configuring identities, git signing, and includes (each if not right) before adding new keys."
		fi

		# Step 1: Fix broken identities (missing SSH block or key file) — one identity at a time
		if [ -n "${_broken_contexts}" ]; then
			printf '\n'
			_gs_print_header "Step 1: Fix identities (SSH config and key file)"
			_old_ifs="${IFS}"; IFS='
'
			for _ctx in ${_broken_contexts}; do
				[ -z "${_ctx}" ] && continue
				# Skip if already fixed (e.g. by a previous fix in this run)
				_still_broken=true
				if grep -q "# GIT_IDENTITIES:${_ctx}:START" "${_ssh_config}" 2>/dev/null; then
					_state_line=$(grep "^context=${_ctx} " "${_state_file}" 2>/dev/null | head -n 1) || true
					_key_path=""
					if [ -n "${_state_line}" ]; then
						_key_path=$(echo "${_state_line}" | sed 's/.* key=\([^ ]*\).*/\1/')
						[ "${_key_path}" = "${_state_line}" ] && _key_path=""
						case "${_key_path}" in "~/"*) _key_path="${HOME}/${_key_path#\~/}" ;; "~") _key_path="${HOME}" ;; esac
					fi
					if [ -z "${_key_path}" ]; then
						_key_path=$(sed -n "/# GIT_IDENTITIES:${_ctx}:START/,/# GIT_IDENTITIES:${_ctx}:END/p" "${_ssh_config}" 2>/dev/null | grep "IdentityFile" | head -n 1 | sed 's/.*IdentityFile[[:space:]]*//' | sed 's/^[[:space:]]*//;s/[[:space:]]*$//') || true
						case "${_key_path}" in "~/"*) _key_path="${HOME}/${_key_path#\~/}" ;; "~") _key_path="${HOME}" ;; esac
					fi
					[ -n "${_key_path}" ] && [ -f "${_key_path}" ] && _still_broken=false
				fi
				[ "${_still_broken}" = "false" ] && continue
				_gs_print_warn "Identity '${_ctx}' has issues (missing SSH config block or key file)."
				if _gs_prompt_yn "Fix identity '${_ctx}' now?" "y"; then
					_state_line=$(grep "^context=${_ctx} " "${_state_file}" 2>/dev/null | head -n 1) || true
					[ -z "${_state_line}" ] && continue
					_key_path=$(echo "${_state_line}" | sed 's/.* key=\([^ ]*\).*/\1/')
					[ "${_key_path}" = "${_state_line}" ] && _key_path=""
					_email=$(echo "${_state_line}" | sed 's/.* email=\([^ ]*\).*/\1/')
					[ "${_email}" = "${_state_line}" ] && _email=""
					_name=$(echo "${_state_line}" | sed 's/.* name="\([^"]*\)".*/\1/' | sed 's/.* name=\([^ ]*\).*/\1/')
					_name_plain=$(echo "${_state_line}" | sed 's/.* name=\([^ ]*\).*/\1/')
					case "${_name}" in *dir=*|*default=*) _name="${_name_plain}" ;; esac
					[ "${_name}" = "${_state_line}" ] && _name=""
					_dir=$(echo "${_state_line}" | sed 's/.* dir=\([^ ]*\).*/\1/')
					[ "${_dir}" = "${_state_line}" ] && _dir=""
					[ "${_dir}" = "default" ] && _dir=""
					_default=$(echo "${_state_line}" | sed 's/.* default=\([^ ]*\).*/\1/')
					[ "${_default}" = "${_state_line}" ] && _default=""
					case "${_key_path}" in "~/"*) _key_path="${HOME}/${_key_path#\~/}" ;; "~") _key_path="${HOME}" ;; esac
					if [ ! -f "${_key_path}" ]; then
						_gs_print_warn "Skipping: key file missing (${_key_path}). Add the key or run full setup."
						continue
					fi
					_gs_add_ssh_host_entry "$_ctx" "$_key_path" "$_default" || true
					_gs_create_identity_gitconfig "$_ctx" "$_name" "$_email" "$_key_path" || true
					_gs_setup_allowed_signers "$_email" "$_key_path" || true
					_gs_add_conditional_include "$_ctx" "$_dir" || true
					_gs_print_success "Identity '${_ctx}' fixed."
				fi
			done
			IFS="${_old_ifs}"
		fi

		# Step 2: Fix git signing (one identity at a time)
		if [ -n "${_signing_broken_contexts}" ] && [ "$_bad" -eq 0 ]; then
			printf '\n'
			_gs_print_header "Step 2: Fix git signing (commit/tag signing)"
			_old_ifs="${IFS}"; IFS='
'
			for _ctx in ${_signing_broken_contexts}; do
				[ -z "${_ctx}" ] && continue
				_state_line=$(grep "^context=${_ctx} " "${_state_file}" 2>/dev/null | head -n 1) || true
				if [ -n "${_state_line}" ]; then
					_key_path=$(echo "${_state_line}" | sed 's/.* key=\([^ ]*\).*/\1/')
					[ "${_key_path}" = "${_state_line}" ] && _key_path=""
					_email=$(echo "${_state_line}" | sed 's/.* email=\([^ ]*\).*/\1/')
					[ "${_email}" = "${_state_line}" ] && _email=""
					_name=$(echo "${_state_line}" | sed 's/.* name="\([^"]*\)".*/\1/' | sed 's/.* name=\([^ ]*\).*/\1/')
					_name_plain=$(echo "${_state_line}" | sed 's/.* name=\([^ ]*\).*/\1/')
					case "${_name}" in *dir=*|*default=*) _name="${_name_plain}" ;; esac
					[ "${_name}" = "${_state_line}" ] && _name=""
					case "${_key_path}" in "~/"*) _key_path="${HOME}/${_key_path#\~/}" ;; "~") _key_path="${HOME}" ;; esac
				else
					_key_path=$(sed -n "/# GIT_IDENTITIES:${_ctx}:START/,/# GIT_IDENTITIES:${_ctx}:END/p" "${_ssh_config}" 2>/dev/null | grep "IdentityFile" | head -n 1 | sed 's/.*IdentityFile[[:space:]]*//' | sed 's/^[[:space:]]*//;s/[[:space:]]*$//') || true
					case "${_key_path}" in "~/"*) _key_path="${HOME}/${_key_path#\~/}" ;; "~") _key_path="${HOME}" ;; esac
					_cfg_ctx="$HOME/.gitconfig-${_ctx}"
					_email=$(git config -f "${_cfg_ctx}" user.email 2>/dev/null) || true
					_name=$(git config -f "${_cfg_ctx}" user.name 2>/dev/null) || true
					[ -z "${_name}" ] && _name="${_ctx}"
				fi
				# Skip if signing already fixed
				_cfg="$HOME/.gitconfig-${_ctx}"
				_signing_ok=true
				if [ ! -f "${_cfg}" ] || [ -z "$(git config -f "${_cfg}" user.signingkey 2>/dev/null)" ] || [ "$(git config -f "${_cfg}" commit.gpgsign 2>/dev/null)" != "true" ]; then
					_signing_ok=false
				fi
				if [ "${_signing_ok}" = "true" ] && [ -n "${_email}" ] && [ -f "${_ssh_dir}/allowed_signers" ]; then
					grep -q "^${_email} " "${_ssh_dir}/allowed_signers" 2>/dev/null || _signing_ok=false
				elif [ "${_signing_ok}" = "true" ] && [ -n "${_email}" ]; then
					_signing_ok=false
				fi
				[ "${_signing_ok}" = "true" ] && continue
				_gs_print_warn "Identity '${_ctx}' has misconfigured git signing (commit/tag signing won't work)."
				if _gs_prompt_yn "Fix signing for '${_ctx}' now?" "y"; then
					if [ -f "${_key_path}" ] && [ -n "${_email}" ]; then
						_gs_create_identity_gitconfig "$_ctx" "$_name" "$_email" "$_key_path" || true
						_gs_setup_allowed_signers "$_email" "$_key_path" || true
						_gs_print_success "Signing fixed for '${_ctx}'."
					elif [ -z "${_state_line}" ]; then
						_gs_print_warn "Need key file and email (add ~/.gitconfig-${_ctx} with user.email or run full setup)."
					fi
				fi
			done
			IFS="${_old_ifs}"
		fi

		# Step 3: Fix conditional includes (one identity at a time)
		if [ -n "${_include_missing_contexts}" ] && [ "$_bad" -eq 0 ]; then
			printf '\n'
			_gs_print_header "Step 3: Fix conditional includes (~/.gitconfig directory-based identity)"
			_old_ifs="${IFS}"; IFS='
'
			for _ctx in ${_include_missing_contexts}; do
				[ -z "${_ctx}" ] && continue
				_state_line=$(grep "^context=${_ctx} " "${_state_file}" 2>/dev/null | head -n 1) || true
				_dir=""
				if [ -n "${_state_line}" ]; then
					_dir=$(echo "${_state_line}" | sed 's/.* dir=\([^ ]*\).*/\1/')
					[ "${_dir}" = "${_state_line}" ] && _dir=""
					[ "${_dir}" = "default" ] && _dir=""
				fi
				[ -z "${_dir}" ] && _dir="${HOME}/code/${_ctx}"
				# Skip if include already present
				_dir_exp="${_dir}"
				case "${_dir_exp}" in "~/"*) _dir_exp="${HOME}/${_dir_exp#\~/}" ;; "~") _dir_exp="${HOME}" ;; esac
				case "${_dir_exp}" in */) ;; *) _dir_exp="${_dir_exp}/" ;; esac
				_has_include=$(git config --global --get "includeIf.gitdir:${_dir_exp}.path" 2>/dev/null) || true
				if [ -n "${_has_include}" ] && [ "${_has_include}" = "${HOME}/.gitconfig-${_ctx}" ]; then
					continue
				fi
				_gs_print_warn "Identity '${_ctx}' is missing conditional include (identity won't apply in directory ${_dir})."
				if _gs_prompt_yn "Add conditional include for '${_ctx}' now?" "y"; then
					_gs_add_conditional_include "$_ctx" "$_dir" || true
					_gs_print_success "Conditional include added for '${_ctx}'."
				fi
			done
			IFS="${_old_ifs}"
		fi

		if [ "${_has_any_issues}" = "true" ]; then
			printf '\n'
			_gs_print_success "Identities, signing, and includes are configured. You can add new identities next."
		fi

		# Step 4: Add new identities (key addition) — only after identities, signing, includes are right
		if [ "$_good" -ge 1 ] && [ "$_bad" -eq 0 ]; then
			printf '\n'
			_gs_print_header "Step 4: Add new identities (key addition)"
			if [ "$_good" -ge 2 ]; then
				_gs_print_info "You have ${_good} identities properly configured."
				if ! _gs_prompt_yn "Add another identity?" "n"; then
					_gs_print_info "Run with --edit to change name, folder, or email."
					return 0
				fi
				_gs_prompt "_more" "How many more identities to add?" "1"
				_more=$(echo "${_more}" | tr -d ' ')
				[ -z "${_more}" ] || [ "${_more}" -lt 1 ] 2>/dev/null && _more=1
				[ "${_more}" -gt 10 ] 2>/dev/null && _more=10
				_identity_count=$((_good + _more))
				_default_context=""
				_default_line=$(grep " default=true" "${_state_file}" 2>/dev/null | head -n 1) || true
				if [ -n "${_default_line}" ]; then
					_default_context=$(echo "${_default_line}" | sed 's/^context=\([^ ]*\).*/\1/')
				fi
				[ -z "${_default_context}" ] && _default_context=$(_gs_get_all_contexts | head -n 1)
				# Skip to "add more" path: no init_ssh_config, no default identity setup, only additional loop
				_add_more_mode=1
			else
				_gs_print_info "You have ${_good} identity properly configured."
				if ! _gs_prompt_yn "Add more identities?" "n"; then
					_gs_print_info "Run with --edit to change name, folder, or email."
					return 0
				fi
				_add_more_mode=0
			fi
		else
			_add_more_mode=0
		fi
	fi

	# When state file missing but SSH config has identity blocks: still walk through signing and includes
	_wizard_skipped_full_setup_prompt=0
	if [ ! -f "$_state_file" ] || [ ! -s "$_state_file" ]; then
		if [ -f "${_ssh_config}" ] && grep -q "# GIT_IDENTITIES:.*:START" "${_ssh_config}" 2>/dev/null; then
			_all_contexts=$(_gs_get_all_contexts)
			_good=0
			_bad=0
			_broken_contexts=""
			_signing_broken_contexts=""
			_include_missing_contexts=""
			_old_ifs="${IFS}"
			IFS='
'
			for _ctx in ${_all_contexts}; do
				[ -z "${_ctx}" ] && continue
				_ctx=$(echo "${_ctx}" | tr -d '\r')
				_ok=true
				if ! grep -q "# GIT_IDENTITIES:${_ctx}:START" "${_ssh_config}" 2>/dev/null; then
					_ok=false
				fi
				_key_path=""
				_email=""
				_dir="${HOME}/code/${_ctx}"
				_cfg="$HOME/.gitconfig-${_ctx}"
				if [ -f "${_ssh_config}" ]; then
					_key_path=$(sed -n "/# GIT_IDENTITIES:${_ctx}:START/,/# GIT_IDENTITIES:${_ctx}:END/p" "${_ssh_config}" 2>/dev/null | grep "IdentityFile" | head -n 1 | sed 's/.*IdentityFile[[:space:]]*//' | sed 's/^[[:space:]]*//;s/[[:space:]]*$//') || true
				fi
				case "${_key_path}" in "~/"*) _key_path="${HOME}/${_key_path#\~/}" ;; "~") _key_path="${HOME}" ;; esac
				[ -n "${_key_path}" ] && [ ! -f "${_key_path}" ] && _ok=false
				if [ -f "${_cfg}" ]; then
					_email=$(git config -f "${_cfg}" user.email 2>/dev/null) || true
				fi
				if [ "${_ok}" = "true" ]; then
					_good=$((_good + 1))
					_signing_ok=true
					if [ ! -f "${_cfg}" ] || [ -z "$(git config -f "${_cfg}" user.signingkey 2>/dev/null)" ] || [ "$(git config -f "${_cfg}" commit.gpgsign 2>/dev/null)" != "true" ]; then
						_signing_ok=false
					fi
					if [ "${_signing_ok}" = "true" ] && [ -n "${_email}" ] && [ -f "${_ssh_dir}/allowed_signers" ]; then
						grep -q "^${_email} " "${_ssh_dir}/allowed_signers" 2>/dev/null || _signing_ok=false
					elif [ "${_signing_ok}" = "true" ] && [ -n "${_email}" ]; then
						_signing_ok=false
					fi
					[ "${_signing_ok}" = "false" ] && _signing_broken_contexts="${_signing_broken_contexts}${_signing_broken_contexts:+
}${_ctx}"
					_dir_exp="${_dir}"
					case "${_dir_exp}" in "~/"*) _dir_exp="${HOME}/${_dir_exp#\~/}" ;; "~") _dir_exp="${HOME}" ;; esac
					case "${_dir_exp}" in */) ;; *) _dir_exp="${_dir_exp}/" ;; esac
					_has_include=$(git config --global --get "includeIf.gitdir:${_dir_exp}.path" 2>/dev/null) || true
					if [ -z "${_has_include}" ] || [ "${_has_include}" != "${HOME}/.gitconfig-${_ctx}" ]; then
						_include_missing_contexts="${_include_missing_contexts}${_include_missing_contexts:+
}${_ctx}"
					fi
				else
					_bad=$((_bad + 1))
					_broken_contexts="${_broken_contexts}${_broken_contexts:+
}${_ctx}"
				fi
			done
			IFS="${_old_ifs}"
			_has_any_issues=false
			[ -n "${_broken_contexts}" ] && _has_any_issues=true
			[ -n "${_signing_broken_contexts}" ] && _has_any_issues=true
			[ -n "${_include_missing_contexts}" ] && _has_any_issues=true
			if [ "${_has_any_issues}" = "true" ]; then
				printf '\n'
				_gs_print_info "We'll walk through configuring identities, git signing, and includes (each if not right) before adding new keys."
			fi
			# Step 1: broken identities (no state line to fix from; prompt to continue with full setup later)
			if [ -n "${_broken_contexts}" ]; then
				printf '\n'
				_gs_print_header "Step 1: Fix identities (SSH config and key file)"
				_gs_print_warn "Identity/identities with missing SSH block or key file need full setup. State file is missing."
				_gs_print_info "We can still fix signing and conditional includes for the identities that are OK."
			fi
			# Step 2: Fix signing (using key/email from SSH config and .gitconfig-ctx)
			if [ -n "${_signing_broken_contexts}" ] && [ "$_bad" -eq 0 ]; then
				printf '\n'
				_gs_print_header "Step 2: Fix git signing (commit/tag signing)"
				_old_ifs="${IFS}"; IFS='
'
				for _ctx in ${_signing_broken_contexts}; do
					[ -z "${_ctx}" ] && continue
					_key_path=$(sed -n "/# GIT_IDENTITIES:${_ctx}:START/,/# GIT_IDENTITIES:${_ctx}:END/p" "${_ssh_config}" 2>/dev/null | grep "IdentityFile" | head -n 1 | sed 's/.*IdentityFile[[:space:]]*//' | sed 's/^[[:space:]]*//;s/[[:space:]]*$//') || true
					case "${_key_path}" in "~/"*) _key_path="${HOME}/${_key_path#\~/}" ;; "~") _key_path="${HOME}" ;; esac
					_cfg="$HOME/.gitconfig-${_ctx}"
					_email=$(git config -f "${_cfg}" user.email 2>/dev/null) || true
					_name=$(git config -f "${_cfg}" user.name 2>/dev/null) || true
					[ -z "${_name}" ] && _name="${_ctx}"
					# Skip if signing already fixed
					_signing_ok=true
					if [ ! -f "${_cfg}" ] || [ -z "$(git config -f "${_cfg}" user.signingkey 2>/dev/null)" ] || [ "$(git config -f "${_cfg}" commit.gpgsign 2>/dev/null)" != "true" ]; then
						_signing_ok=false
					fi
					if [ "${_signing_ok}" = "true" ] && [ -n "${_email}" ] && [ -f "${_ssh_dir}/allowed_signers" ]; then
						grep -q "^${_email} " "${_ssh_dir}/allowed_signers" 2>/dev/null || _signing_ok=false
					elif [ "${_signing_ok}" = "true" ] && [ -n "${_email}" ]; then
						_signing_ok=false
					fi
					[ "${_signing_ok}" = "true" ] && continue
					_gs_print_warn "Identity '${_ctx}' has misconfigured git signing (commit/tag signing won't work)."
					if _gs_prompt_yn "Fix signing for '${_ctx}' now?" "y"; then
						if [ -f "${_key_path}" ] && [ -n "${_email}" ]; then
							_gs_create_identity_gitconfig "$_ctx" "$_name" "$_email" "$_key_path" || true
							_gs_setup_allowed_signers "$_email" "$_key_path" || true
							_gs_print_success "Signing fixed for '${_ctx}'."
						else
							_gs_print_warn "Need key file and email (add ~/.gitconfig-${_ctx} with user.email or run full setup)."
						fi
					fi
				done
				IFS="${_old_ifs}"
			fi
			# Step 3: Fix conditional includes (default dir ~/code/ctx when no state file)
			if [ -n "${_include_missing_contexts}" ] && [ "$_bad" -eq 0 ]; then
				printf '\n'
				_gs_print_header "Step 3: Fix conditional includes (~/.gitconfig directory-based identity)"
				_old_ifs="${IFS}"; IFS='
'
				for _ctx in ${_include_missing_contexts}; do
					[ -z "${_ctx}" ] && continue
					_dir="${HOME}/code/${_ctx}"
					# Skip if include already present
					_dir_exp="${_dir}"
					case "${_dir_exp}" in "~/"*) _dir_exp="${HOME}/${_dir_exp#\~/}" ;; "~") _dir_exp="${HOME}" ;; esac
					case "${_dir_exp}" in */) ;; *) _dir_exp="${_dir_exp}/" ;; esac
					_has_include=$(git config --global --get "includeIf.gitdir:${_dir_exp}.path" 2>/dev/null) || true
					if [ -n "${_has_include}" ] && [ "${_has_include}" = "${HOME}/.gitconfig-${_ctx}" ]; then
						continue
					fi
					_gs_print_warn "Identity '${_ctx}' is missing conditional include (identity won't apply in directory ${_dir})."
					if _gs_prompt_yn "Add conditional include for '${_ctx}' now?" "y"; then
						_gs_add_conditional_include "$_ctx" "$_dir" || true
						_gs_print_success "Conditional include added for '${_ctx}'."
					fi
				done
				IFS="${_old_ifs}"
			fi
			if [ "${_has_any_issues}" = "true" ]; then
				printf '\n'
				_gs_print_success "Identities, signing, and includes are configured. You can add new identities next."
			fi
			_add_more_mode=0
			_wizard_skipped_full_setup_prompt=1
		fi
	fi

	_add_more_mode="${_add_more_mode:-0}"

	# When no state file: don't jump straight into creation if existing config exists; acknowledge quick fixes
	if [ ! -f "$_state_file" ] || [ ! -s "$_state_file" ]; then
		if [ "${_wizard_skipped_full_setup_prompt:-0}" = "1" ]; then
			# Already walked through signing/includes for SSH-only identities; no prompt
			:
		elif [ ! -f "${_ssh_config}" ] || ! grep -q "# GIT_IDENTITIES:.*:START" "${_ssh_config}" 2>/dev/null; then
			printf '\n'
			_gs_print_info "No existing identity state. Quick fixes (SSH agent, permissions) have been applied."
			printf '\n'
		else
			printf '\n'
			_gs_print_warn "Found existing identity blocks in ~/.ssh/config but no state file."
			_gs_print_info "Run --diagnose to see issues. Full setup will back up and overwrite SSH config."
			if ! _gs_prompt_yn "Continue with full setup?" "n"; then
				_gs_print_info "Run ./git-setup.sh --diagnose then ./git-setup.sh --wizard to fix existing setup."
				return 0
			fi
			printf '\n'
		fi
	fi

	if [ "$_add_more_mode" = "1" ]; then
		# Add-more path: already have _identity_count, _default_context; skip init, only add new identities
		_remaining=$((_identity_count - _good))
		_has_existing_keys="true"
		_contexts_file=$(_gs_mktemp_tracked) || _contexts_file=""
		_keys_file=$(_gs_mktemp_tracked) || _keys_file=""
		[ -z "${_contexts_file}" ] || [ -z "${_keys_file}" ] && { _gs_print_error "Failed to create temp files"; return 1; }
		_all_existing=$(_gs_get_all_contexts)
		for _ctx in ${_all_existing}; do
			[ -z "${_ctx}" ] && continue
			echo "${_ctx}" >>"$_contexts_file"
			_state_ln=$(grep "^context=${_ctx} " "${_state_file}" 2>/dev/null | head -n 1) || true
			_key=""
			if [ -n "${_state_ln}" ]; then
				_key=$(echo "${_state_ln}" | sed 's/.* key=\([^ ]*\).*/\1/')
				[ "${_key}" = "${_state_ln}" ] && _key=""
				case "${_key}" in "~/"*) _key="${HOME}/${_key#\~/}" ;; "~") _key="${HOME}" ;; esac
			fi
			echo "${_ctx}|${_key}" >>"$_keys_file"
		done
		printf '\n'
		_gs_print_info "Adding ${_remaining} more identity/identities (existing ${_good} unchanged)."
	else
		printf 'This script will help you set up multiple GitHub identities with:\n'
		printf '  • Separate SSH keys per identity (use existing or generate new)\n'
		printf '  • SSH config with host aliases\n'
		printf '  • Conditional git configs per directory\n'
		printf '  • SSH commit signing\n'
		printf '  • Automatic key upload to GitHub (optional)\n'
		printf '\n'

		# Discover existing SSH keys
		_has_existing_keys="false"
		if _gs_discover_existing_keys; then
			_has_existing_keys="true"
		fi

		# Ask how many identities
		_gs_prompt "_identity_count" "How many identities do you want to set up? (total identities; you can reuse existing keys)" "2"

		# Validate identity count
		case "$_identity_count" in
		'' | *[!0-9]*)
			_gs_print_error "Invalid number. Using 2."
			_identity_count=2
			;;
		*)
			if [ "$_identity_count" -lt 1 ]; then
				_gs_print_error "Invalid number. Using 2."
				_identity_count=2
			fi
			;;
		esac

		if [ "$_identity_count" -gt 10 ]; then
			_gs_print_warn "That's a lot of identities! Limiting to 10."
			_identity_count=10
		fi

		# Determine which is default
		printf '\n'
		if [ "$_use_color" = "true" ]; then
			printf "\033[33mOne identity will be the 'default' for github.com\033[0m\n"
			printf 'Other identities will use aliases like git@github-<context>:user/repo.git\n'
		else
			printf "One identity will be the 'default' for github.com\n"
			printf 'Other identities will use aliases like git@github-<context>:user/repo.git\n'
		fi
		printf '\n'
		_gs_prompt "_default_context" "Which context should be the DEFAULT identity for github.com? (e.g., 'personal' or 'work')" "personal"

		# Validate default context name
		while ! _gs_validate_context_name "$_default_context"; do
			_gs_prompt "_default_context" "Enter a valid context name"
		done

		# Initialize SSH config (backs up existing, creates fresh)
		_gs_init_ssh_config

		# Setup GitHub known_hosts to prevent host verification prompts
		_gs_setup_known_hosts

		# Set up each identity - use temp files to track contexts and keys
		_contexts_file=$(_gs_mktemp_tracked) || _contexts_file=""
		_keys_file=$(_gs_mktemp_tracked) || _keys_file=""
		[ -z "${_contexts_file}" ] || [ -z "${_keys_file}" ] && { _gs_print_error "Failed to create temp files"; return 1; }

		printf '\n'
		_gs_print_info "Configuring DEFAULT identity for github.com: '$_default_context'"
		_context="$_default_context"
		echo "$_context" >>"$_contexts_file"
		_GS_LAST_IDENTITY_KEY_PATH=""
		_gs_setup_identity "$_context" "true" "$_has_existing_keys" || true
		_key_path="${_GS_LAST_IDENTITY_KEY_PATH:-}"
		if [ -z "$_key_path" ]; then
			_gs_print_warn "No key path recorded for '$_context'"
		fi
		echo "${_context}|${_key_path}" >>"$_keys_file"

		_remaining=$((_identity_count - 1))
	fi
	# Keep adding identities until we have _identity_count or user declines
	while true; do
		_i=1
		while [ "$_i" -le "$_remaining" ]; do
			printf '\n'
			if [ "$_default_context" = "work" ]; then
				_suggestion="personal"
			else
				_suggestion="work"
			fi
			_gs_prompt "_context" "Enter context name for additional identity #$_i (non-default)" "$_suggestion"

			# Validate context name
			while ! _gs_validate_context_name "$_context"; do
				_gs_prompt "_context" "Enter a valid context name for additional identity #$_i"
			done

			# Check for duplicate
			if grep -q "^${_context}$" "$_contexts_file" 2>/dev/null; then
				_gs_print_error "Context '$_context' already used. Choose a different name."
				continue
			fi

			echo "$_context" >>"$_contexts_file"

			_GS_LAST_IDENTITY_KEY_PATH=""
			_gs_setup_identity "$_context" "false" "$_has_existing_keys" || true
			_key_path="${_GS_LAST_IDENTITY_KEY_PATH:-}"
			if [ -z "$_key_path" ]; then
				_gs_print_warn "No key path recorded for '$_context'"
			fi
			echo "${_context}|${_key_path}" >>"$_keys_file"

			_i=$((_i + 1))
		done
		_ctx_count=$(wc -l <"$_contexts_file" | tr -d ' ')
		[ "$_ctx_count" -ge "$_identity_count" ] && break
		printf '\n'
		_gs_print_warn "Only $_ctx_count of $_identity_count identities configured."
		if ! _gs_prompt_yn "Add missing identity now?" "y"; then
			break
		fi
		_remaining=$((_identity_count - _ctx_count))
	done

	# If user asked for 2+ identities, ensure that many are in SSH config with names
	_ctx_count=$(wc -l <"$_contexts_file" | tr -d ' ')
	if [ "$_identity_count" -ge 2 ] && [ "$_ctx_count" -lt "$_identity_count" ]; then
		_gs_print_info "Run ./git-setup.sh --wizard again to add the missing one(s)."
	fi
	_missing_in_ssh=0
	_ssh_config="${GIT_SETUP_SSH_CONFIG:-$HOME/.ssh/config}"
	if [ -f "$_ssh_config" ] && [ "$_ctx_count" -gt 0 ]; then
		while IFS= read -r _ctx_line || [ -n "${_ctx_line}" ]; do
			[ -z "${_ctx_line}" ] && continue
			if ! grep -q "# GIT_IDENTITIES:${_ctx_line}:START" "$_ssh_config" 2>/dev/null; then
				_missing_in_ssh=$((_missing_in_ssh + 1))
				_gs_print_warn "Identity '${_ctx_line}' missing from SSH config (Host block not found)."
			fi
		done <"$_contexts_file"
		if [ "$_missing_in_ssh" -gt 0 ]; then
			_gs_print_info "Run ./git-setup.sh --wizard again to fix SSH config."
		fi
	fi

	# Set global git config defaults if not set
	if [ -z "$(git config --global user.email 2>/dev/null)" ]; then
		_gs_print_info "Setting global git config to default identity..."
		_default_config="$HOME/.gitconfig-${_default_context}"
		if [ -f "$_default_config" ]; then
			_default_name=$(git config -f "$_default_config" user.name 2>/dev/null) || _default_name=""
			_default_email=$(git config -f "$_default_config" user.email 2>/dev/null) || _default_email=""
			if [ "$_dry_run" != "true" ]; then
				git config --global user.name "$_default_name" 2>/dev/null || _gs_print_warn "Failed to set global user.name"
				git config --global user.email "$_default_email" 2>/dev/null || _gs_print_warn "Failed to set global user.email"
			else
				_gs_print_dry "Would set global user.name=$_default_name"
				_gs_print_dry "Would set global user.email=$_default_email"
			fi
		fi
	fi

	# Set global gpg.format for SSH commit signing if not set (so diagnostics show "SSH" not "not set")
	if [ -z "$(git config --global gpg.format 2>/dev/null)" ]; then
		if [ "$_dry_run" != "true" ]; then
			git config --global gpg.format ssh 2>/dev/null || true
		else
			_gs_print_dry "Would set global gpg.format = ssh"
		fi
	fi

	# Force SSH for GitHub globally
	_gs_print_info "Enforcing SSH protocol for all GitHub HTTPS URLs..."
	if [ "$_dry_run" != "true" ]; then
		git config --global url."git@github.com:".insteadOf "https://github.com/" 2>/dev/null ||
			_gs_print_warn "Failed to set SSH URL rewrite rule"
	else
		_gs_print_dry "Would set url.git@github.com:.insteadOf = https://github.com/"
	fi

	# Show summary
	_gs_print_wizard_summary "$_contexts_file" "$_keys_file" "$_default_context"

	_ctx_count=$(wc -l <"$_contexts_file" | tr -d ' ')
	_gs_log_info "Setup completed successfully with $_ctx_count identities"

	# Run connection fixing then diagnostics; if issues remain, offer to run wizard again
	printf '\n'
	_gs_print_info "Running quick check..."
	# Fix failed GitHub connections (re-upload keys for any identity that failed and has a saved PAT)
	_GS_FIX_FAILED_UPLOADED=0
	GIT_SETUP_FIX_CONNECTIONS_QUIET=1 _gs_fix_failed_connections 2>/dev/null || true
	if [ "${_GS_FIX_FAILED_UPLOADED:-0}" -gt 0 ]; then
		_gs_print_success "Re-uploaded ${_GS_FIX_FAILED_UPLOADED} key(s) for failed connections."
	fi
	set +e
	_gs_run_diagnostics >/dev/null 2>&1
	_check_ret=$?
	set -e
	_issues="${_GS_LAST_DIAGNOSTICS_ISSUES:-0}"
	if [ "${_issues}" -gt 0 ] || [ "${_check_ret}" -ne 0 ]; then
		printf '\n'
		_gs_print_warn "Some issues remain (e.g. signing, conditional includes, or missing identities)."
		if _gs_prompt_yn "Run the wizard again to fix them?" "y"; then
			printf '\n'
			GIT_SETUP_WIZARD_SKIP_HEADER=1 _gs_run_wizard
		fi
	fi
}
