#!/bin/sh
# lib/modes/fix_failed_connections.sh - Re-upload SSH keys for failed GitHub connections (POSIX sh)
#
# Required variables (set by main script):
#   GIT_SETUP_SSH_CONFIG  - Path to SSH config
#   GIT_SETUP_STATE_FILE  - Path to identity state file
#
# Required functions:
#   _gs_get_all_contexts, _gs_test_github_auth, _gs_upload_key_to_github
#   _gs_get_env_var, _gs_to_upper
#   _gs_print_header, _gs_print_info, _gs_print_success, _gs_print_warn

# Source guard - only load once
case "${_GS_SOURCED_LIBS-}" in
*:fix_failed_connections:*) return 0 2>/dev/null || exit 0 ;;
esac
_GS_SOURCED_LIBS="${_GS_SOURCED_LIBS-}:fix_failed_connections:"

# Re-upload SSH keys to GitHub for identities that failed the connection test.
# Uses saved PATs (GH_TOKEN_<CONTEXT>). Sets _GS_FIX_FAILED_UPLOADED to count uploaded.
# Usage: _gs_fix_failed_connections
_gs_fix_failed_connections() {
	_ssh_config="${GIT_SETUP_SSH_CONFIG:-${HOME}/.ssh/config}"
	_state_file="${GIT_SETUP_STATE_FILE:-${HOME}/.ssh/.git-ssh-identities.json}"
	_uploaded=0
	_quiet="${GIT_SETUP_FIX_CONNECTIONS_QUIET:-0}"

	_all_contexts=$(_gs_get_all_contexts) || _all_contexts=""
	if [ -z "${_all_contexts}" ]; then
		return 0
	fi

	if [ "${_quiet}" != "1" ]; then
		_gs_print_header "Fix failed GitHub connections"
		_gs_print_info "Re-uploading SSH keys for failed identities (uses saved PATs from .env)"
		printf '\n'
	fi

	_old_ifs="${IFS}"
	IFS='
'
	for _ctx in ${_all_contexts}; do
		[ -z "${_ctx}" ] && continue

		_host_alias=""
		_key_path=""

		# Get host and key path from SSH config
		if [ -r "${_ssh_config}" ]; then
			_in_block=false
			while IFS= read -r _line; do
				case "${_line}" in
				"# GIT_IDENTITIES:${_ctx}:START")
					_in_block=true
					;;
				"# GIT_IDENTITIES:${_ctx}:END")
					_in_block=false
					;;
				*)
					if [ "${_in_block}" = "true" ]; then
						case "${_line}" in
						Host\ *)
							_host_alias=$(echo "${_line}" | awk '{print $2}')
							;;
						*IdentityFile\ *)
							_key_path=$(echo "${_line}" | sed 's/.*IdentityFile[[:space:]]*//')
							_key_path=$(echo "${_key_path}" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')
							;;
						esac
					fi
					;;
				esac
			done <"${_ssh_config}"
		fi

		# If no key from SSH config, try state file
		if [ -z "${_key_path}" ] && [ -f "${_state_file}" ]; then
			_state_line=$(grep "^context=${_ctx} " "${_state_file}" 2>/dev/null | head -n 1) || true
			if [ -n "${_state_line}" ]; then
				_key_path=$(echo "${_state_line}" | sed 's/.* key=\([^ ]*\).*/\1/')
				[ "${_key_path}" = "${_state_line}" ] && _key_path=""
			fi
		fi

		# Expand ~ in key path
		case "${_key_path}" in
		"~/"*) _key_path="${HOME}/${_key_path#\~/}" ;;
		"~") _key_path="${HOME}" ;;
		esac

		# Skip if connection already works
		if [ -n "${_host_alias}" ] && _gs_test_github_auth "${_host_alias}" 5; then
			continue
		fi

		# Connection failed: need PAT and key file to re-upload
		_ctx_upper=$(_gs_to_upper "$_ctx")
		_token_var="GH_TOKEN_${_ctx_upper}"
		_token=$(_gs_get_env_var "$_token_var")

		if [ -z "${_token}" ]; then
			[ "${_quiet}" != "1" ] && _gs_print_warn "No PAT for '${_ctx}' (${_token_var}). Add to .env or run wizard to upload key."
			continue
		fi
		if [ -z "${_key_path}" ] || [ ! -f "${_key_path}" ]; then
			[ "${_quiet}" != "1" ] && _gs_print_warn "No key file for '${_ctx}' (${_key_path}). Skip upload."
			continue
		fi

		[ "${_quiet}" != "1" ] && _gs_print_info "Re-uploading key for '${_ctx}'..."
		if _gs_upload_key_to_github "$_ctx" "$_token" "$_key_path"; then
			_uploaded=$((_uploaded + 1))
		fi
	done
	IFS="${_old_ifs}"

	_GS_FIX_FAILED_UPLOADED="${_uploaded}"
	if [ "${_uploaded}" -gt 0 ] && [ "${_quiet}" != "1" ]; then
		printf '\n'
		_gs_print_success "Re-uploaded ${_uploaded} key(s). Run --status or --test to verify."
	fi
	return 0
}
