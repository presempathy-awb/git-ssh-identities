#!/bin/sh
# lib/modes/add_single_identity.sh - Add a single new identity (POSIX sh)
#
# Required variables (set by main script):
#   GIT_SETUP_SSH_CONFIG  - Path to SSH config file
#
# Required functions from other lib files:
#   _gs_print_header, _gs_print_error, _gs_print_info, _gs_print_success, _gs_print_warn
#   _gs_discover_existing_keys, _gs_prompt, _gs_prompt_yn, _gs_validate_context_name
#   _gs_setup_identity

# Source guard - only load once
case "${_GS_SOURCED_LIBS-}" in
*:add_single_identity:*) return 0 2>/dev/null || exit 0 ;;
esac
_GS_SOURCED_LIBS="${_GS_SOURCED_LIBS-}:add_single_identity:"

# Add a single new identity
# Usage: _gs_add_single_identity
_gs_add_single_identity() {
	_ssh_config="${GIT_SETUP_SSH_CONFIG:-${HOME}/.ssh/config}"

	_gs_print_header "Add New Identity"

	# Discover existing keys
	_has_existing_keys="false"
	if _gs_discover_existing_keys; then
		_has_existing_keys="true"
	fi

	# Get context name
	_gs_prompt "_context" "Enter context name for new identity (e.g., freelance, client-xyz)"
	while ! _gs_validate_context_name "${_context}"; do
		_gs_prompt "_context" "Enter a valid context name"
	done

	# Check if already exists
	if grep -q "# GIT_IDENTITIES:${_context}:START" "${_ssh_config}" 2>/dev/null; then
		_gs_print_error "Identity '${_context}' already exists"
		_gs_print_info "Use --remove first, or --rotate to regenerate the key"
		return 1
	fi

	# Ask if this should be default
	_is_default="false"
	if _gs_prompt_yn "Should this be the default identity for github.com?"; then
		_is_default="true"
		_gs_print_warn "This will change the default identity. Previous default will need an alias."
	fi

	# Collect info and set up
	_GS_LAST_IDENTITY_KEY_PATH=""
	_gs_setup_identity "${_context}" "${_is_default}" "${_has_existing_keys}"
	_key_path="${_GS_LAST_IDENTITY_KEY_PATH:-}"
	if [ -z "$_key_path" ]; then
		_gs_print_warn "No key path recorded for '${_context}'"
	fi

	_gs_print_success "Identity '${_context}' added successfully!"
}
