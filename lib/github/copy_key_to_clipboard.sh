#!/bin/sh
# lib/github/copy_key_to_clipboard.sh - Copy public key to clipboard interactively (POSIX sh)
# Source this file after output.sh, input.sh, and compat.sh
#
# Required variables (set by main script):
#   GIT_SETUP_SSH_CONFIG  - Path to SSH config file
#
# Required functions:
#   _gs_print_*() - from lib/output.sh
#   _gs_select_identity_from_list() - from lib/input.sh
#   _gs_copy_to_clipboard() - from lib/compat.sh

# Source guard - only load once
case "${_GS_SOURCED_LIBS-}" in
*:copy_key_to_clipboard:*) return 0 2>/dev/null || exit 0 ;;
esac
_GS_SOURCED_LIBS="${_GS_SOURCED_LIBS-}:copy_key_to_clipboard:"

# ═══════════════════════════════════════════════════════════════════════════════
# COPY KEY TO CLIPBOARD
# ═══════════════════════════════════════════════════════════════════════════════

# Copy public key to clipboard interactively
# Usage: _gs_copy_key_to_clipboard
_gs_copy_key_to_clipboard() {
	_ssh_config="${GIT_SETUP_SSH_CONFIG:-${HOME}/.ssh/config}"

	_gs_print_header "Copy Public Key to Clipboard"

	_context=$(_gs_select_identity_from_list "Select identity:") || return $?

	_key_path=""

	# Get key path from SSH config
	_in_block=false
	while IFS= read -r _line; do
		case "${_line}" in
		"# GIT_IDENTITIES:${_context}:START")
			_in_block=true
			;;
		"# GIT_IDENTITIES:${_context}:END")
			_in_block=false
			;;
		*)
			if [ "${_in_block}" = "true" ]; then
				# Match IdentityFile line
				case "${_line}" in
				*IdentityFile\ *)
					_key_path=$(echo "${_line}" | sed 's/.*IdentityFile[[:space:]]*//')
					# Trim whitespace
					_key_path=$(echo "${_key_path}" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')
					;;
				esac
			fi
			;;
		esac
	done <"${_ssh_config}"

	_pub_key="${_key_path}.pub"

	if [ ! -f "${_pub_key}" ]; then
		_gs_print_error "Public key not found: ${_pub_key}"
		return 1
	fi

	# Use compat helper for clipboard
	if cat "${_pub_key}" | _gs_copy_to_clipboard; then
		_gs_print_success "Public key copied to clipboard!"
	else
		_gs_print_warn "No clipboard available. Here's your public key:"
		printf '\n'
		cat "${_pub_key}"
		printf '\n'
	fi

	_gs_print_info "Add this key at: https://github.com/settings/ssh/new"
}
