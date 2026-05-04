#!/bin/sh
# lib/modes/remove_single_identity.sh - Remove a single identity (POSIX sh)
#
# Required functions from other lib files:
#   _gs_print_header, _gs_print_info, _gs_print_success, _gs_print_warn
#   _gs_select_identity_from_list, _gs_prompt_yn, _gs_to_upper
#   _gs_remove_ssh_host_entry, _gs_remove_identity_gitconfig, _gs_remove_conditional_include
#   _gs_remove_from_allowed_signers, _gs_remove_env_var, _gs_remove_identity_state

# Source guard - only load once
case "${_GS_SOURCED_LIBS-}" in
*:remove_single_identity:*) return 0 2>/dev/null || exit 0 ;;
esac
_GS_SOURCED_LIBS="${_GS_SOURCED_LIBS-}:remove_single_identity:"

# Remove a single identity
# Usage: _gs_remove_single_identity
_gs_remove_single_identity() {
	_gs_print_header "Remove Identity"

	_context=$(_gs_select_identity_from_list "Select identity to remove:") || return $?

	printf '\n'
	_gs_print_warn "This will remove:"
	printf "  - SSH config entry for '%s'\n" "${_context}"
	printf "  - Git config file ~/.gitconfig-%s\n" "${_context}"
	printf '  - Conditional include from ~/.gitconfig\n'
	printf '  - Entry from allowed_signers\n'
	printf '  - Token from .env file\n'
	printf '\n'
	_gs_print_warn "SSH key files will NOT be deleted (do this manually if needed)"
	printf '\n'

	if ! _gs_prompt_yn "Are you sure you want to remove '${_context}'?"; then
		_gs_print_info "Cancelled"
		return 0
	fi

	# Get email for allowed_signers removal (use git config for proper parsing)
	_email=""
	_config_file="${HOME}/.gitconfig-${_context}"
	if [ -f "${_config_file}" ]; then
		_email=$(git config -f "${_config_file}" user.email 2>/dev/null) || _email=""
	fi

	# Remove everything
	_gs_remove_ssh_host_entry "${_context}"
	_gs_remove_identity_gitconfig "${_context}"
	_gs_remove_conditional_include "${_context}"
	[ -n "${_email}" ] && _gs_remove_from_allowed_signers "${_email}"

	# Convert context to uppercase for token var
	_ctx_upper=$(_gs_to_upper "${_context}")
	_gs_remove_env_var "GH_TOKEN_${_ctx_upper}"
	_gs_remove_identity_state "${_context}"

	_gs_print_success "Identity '${_context}' removed"
}
