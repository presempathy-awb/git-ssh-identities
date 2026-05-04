#!/bin/sh
# lib/github/verify_github_tokens.sh - Verify all configured GitHub tokens (POSIX sh)
# Source this file after output.sh, env.sh, state.sh, and get_github_username.sh
#
# Required variables (set by main script):
#   GIT_SETUP_USE_COLOR   - Boolean for color output
#
# Required functions:
#   _gs_print_*() - from lib/output.sh
#   _gs_get_all_contexts() - from lib/state.sh
#   _gs_get_env_var() - from lib/env.sh
#   _gs_to_upper() - from lib/compat.sh
#   _gs_get_github_username() - from lib/github/get_github_username.sh

# Source guard - only load once
case "${_GS_SOURCED_LIBS-}" in
*:verify_github_tokens:*) return 0 2>/dev/null || exit 0 ;;
esac
_GS_SOURCED_LIBS="${_GS_SOURCED_LIBS-}:verify_github_tokens:"

# ═══════════════════════════════════════════════════════════════════════════════
# VERIFY GITHUB TOKENS
# ═══════════════════════════════════════════════════════════════════════════════

# Verify all configured GitHub tokens
# Usage: _gs_verify_github_tokens
_gs_verify_github_tokens() {
	_use_color="${GIT_SETUP_USE_COLOR:-true}"

	_gs_print_header "Verifying GitHub Tokens"

	_all_contexts=$(_gs_get_all_contexts)

	if [ -z "${_all_contexts}" ]; then
		_gs_print_warn "No configured identities found"
		return 0
	fi

	# Iterate over colon-separated contexts
	_old_ifs="${IFS}"
	IFS=':'
	for _ctx in ${_all_contexts}; do
		[ -z "${_ctx}" ] && continue

		# Convert context to uppercase for token var name
		_ctx_upper=$(_gs_to_upper "${_ctx}")
		_token_var="GH_TOKEN_${_ctx_upper}"
		_token=$(_gs_get_env_var "${_token_var}")

		if [ -z "${_token}" ]; then
			if [ "${_use_color}" = "true" ]; then
				printf '  \033[33m%s\033[0m: No token configured\n' "${_ctx}"
			else
				printf '  %s: No token configured\n' "${_ctx}"
			fi
			continue
		fi

		printf '  %s: Verifying... ' "${_ctx}"
		_username=$(_gs_get_github_username "${_token}")

		if [ -n "${_username}" ]; then
			if [ "${_use_color}" = "true" ]; then
				printf '\033[32m✓ @%s\033[0m\n' "${_username}"
			else
				printf 'OK - @%s\n' "${_username}"
			fi
		else
			if [ "${_use_color}" = "true" ]; then
				printf '\033[31m✗ Invalid or expired token\033[0m\n'
			else
				printf 'FAILED - Invalid or expired token\n'
			fi
		fi
	done
	IFS="${_old_ifs}"
	printf '\n'
}
