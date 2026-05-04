#!/bin/sh
# lib/modes/rotate_identity_key.sh - Rotate SSH key for an identity (POSIX sh)
#
# Required variables (set by main script):
#   GIT_SETUP_SSH_CONFIG  - Path to SSH config file
#   GIT_SETUP_USE_COLOR   - Boolean for color output
#
# Required functions from other lib files:
#   _gs_print_header, _gs_print_info, _gs_print_success, _gs_print_warn
#   _gs_select_identity_from_list, _gs_prompt, _gs_prompt_yn, _gs_to_upper
#   _gs_generate_ssh_key, _gs_add_ssh_host_entry, _gs_setup_allowed_signers
#   _gs_create_identity_gitconfig, _gs_get_env_var, _gs_upload_key_to_github
#   _gs_load_identity_state, _gs_save_identity_state

# Source guard - only load once
case "${_GS_SOURCED_LIBS-}" in
*:rotate_identity_key:*) return 0 2>/dev/null || exit 0 ;;
esac
_GS_SOURCED_LIBS="${_GS_SOURCED_LIBS-}:rotate_identity_key:"

# Rotate SSH key for an identity
# Usage: _gs_rotate_identity_key
_gs_rotate_identity_key() {
	_ssh_config="${GIT_SETUP_SSH_CONFIG:-${HOME}/.ssh/config}"
	_use_color="${GIT_SETUP_USE_COLOR:-true}"

	_gs_print_header "Rotate SSH Key"

	_context=$(_gs_select_identity_from_list "Select identity to rotate key for:") || return $?

	# Get current email from config (use git config for proper parsing)
	_config_file="${HOME}/.gitconfig-${_context}"
	_email=""
	if [ -f "${_config_file}" ]; then
		_email=$(git config -f "$_config_file" user.email 2>/dev/null) || _email=""
	fi

	if [ -z "$_email" ]; then
		_gs_prompt "_email" "Enter email for this identity"
	fi

	printf '\n'
	_gs_print_warn "This will:"
	printf '  - Generate a new SSH key (old key backed up)\n'
	printf '  - Update SSH config to use new key\n'
	printf '  - Update allowed_signers\n'
	printf "  - You'll need to add the new key to GitHub\n"
	printf '\n'

	if ! _gs_prompt_yn "Continue with key rotation?"; then
		_gs_print_info "Cancelled"
		return 0
	fi

	# Generate new key (will backup old one)
	_new_key_path=$(_gs_generate_ssh_key "$_context" "$_email")

	# Update SSH config entry
	# First determine if this is default
	_is_default="false"
	if grep -A5 "# GIT_IDENTITIES:${_context}:START" "$_ssh_config" | grep -q "^Host github.com$"; then
		_is_default="true"
	fi

	_gs_add_ssh_host_entry "$_context" "$_new_key_path" "$_is_default"

	# Update allowed_signers
	_gs_setup_allowed_signers "$_email" "$_new_key_path"

	# Update identity gitconfig (use git config for proper parsing)
	_name=""
	if [ -f "$_config_file" ]; then
		_name=$(git config -f "$_config_file" user.name 2>/dev/null) || _name=""
	fi
	[ -n "$_name" ] && _gs_create_identity_gitconfig "$_context" "$_name" "$_email" "$_new_key_path"

	# Update state file with new key path (preserve dir and default from current state)
	_code_dir="${HOME}/code/${_context}"
	_state_line=$(_gs_load_identity_state "${_context}") || true
	if [ -n "${_state_line}" ]; then
		_code_dir=$(echo "${_state_line}" | sed -n 's/.* dir=\([^ ]*\).*/\1/p')
		[ "${_code_dir}" = "${_state_line}" ] && _code_dir=""
		[ "${_code_dir}" = "default" ] && _code_dir=""
		[ -z "${_code_dir}" ] && _code_dir="${HOME}/code/${_context}"
		case "${_code_dir}" in "~/"*) _code_dir="${HOME}/${_code_dir#\~/}" ;; "~") _code_dir="${HOME}" ;; esac
	fi
	# #region agent log
	_ts=$(date +%s)000 2>/dev/null || _ts=0
	_has_tilde=0; case "${_code_dir}" in ~*) _has_tilde=1 ;; esac
	_dlog_line="{\"location\":\"rotate_identity_key.sh:before_save\",\"message\":\"code_dir_before_save\",\"hypothesisId\":\"B\",\"data\":{\"code_dir_len\":${#_code_dir},\"has_tilde\":$_has_tilde},\"timestamp\":$_ts,\"sessionId\":\"debug-session\",\"runId\":\"run1\"}"
	printf '%s\n' "$_dlog_line" >> ${GIT_IDENTITIES_ROOT:-.}/debug.log 2>/dev/null
	printf '%s\n' "$_dlog_line" >> /tmp/git-ssh-identities-debug.log 2>/dev/null
	printf '%s\n' "$_dlog_line" >> ${GIT_IDENTITIES_ROOT:-.}/debug-run.log 2>/dev/null
	# #endregion
	_gs_save_identity_state "$_context" "$_new_key_path" "$_email" "${_name:-$_context}" "$_code_dir" "$_is_default" || true

	# Offer to upload to GitHub
	_ctx_upper=$(_gs_to_upper "$_context")
	_token_var="GH_TOKEN_${_ctx_upper}"
	_gh_token=$(_gs_get_env_var "$_token_var")

	if [ -n "$_gh_token" ]; then
		if _gs_prompt_yn "Upload new key to GitHub?"; then
			_gs_upload_key_to_github "$_context" "$_gh_token" "$_new_key_path"
		fi
	else
		_gs_print_warn "No GitHub token found. Add new key manually:"
		if [ "$_use_color" = "true" ]; then
			printf '  1. Copy: \033[36mcat %s.pub\033[0m\n' "$_new_key_path"
			printf '  2. Add at: \033[34mhttps://github.com/settings/ssh/new\033[0m\n'
		else
			printf '  1. Copy: cat %s.pub\n' "$_new_key_path"
			printf '  2. Add at: https://github.com/settings/ssh/new\n'
		fi
	fi

	_gs_print_success "Key rotation complete for '$_context'"
	_gs_print_info "Don't forget to remove the old key from GitHub if no longer needed"
}
