#!/bin/sh
# lib/github/test_github_auth.sh - Test GitHub SSH authentication (POSIX sh)
# Source this file after output.sh
#
# Required variables (set by main script):
#   GIT_SETUP_DRY_RUN     - Boolean for dry-run mode
#   GIT_SETUP_USE_COLOR   - Boolean for color output

# Source guard - only load once
case "${_GS_SOURCED_LIBS-}" in
*:test_github_auth:*) return 0 2>/dev/null || exit 0 ;;
esac
_GS_SOURCED_LIBS="${_GS_SOURCED_LIBS-}:test_github_auth:"

# ═══════════════════════════════════════════════════════════════════════════════
# SSH CONNECTION TESTING
# ═══════════════════════════════════════════════════════════════════════════════

# Test GitHub SSH authentication
# Usage: if _gs_test_github_auth "github.com" 5; then ...
# Returns 0 on success, 1 on failure
_gs_test_github_auth() {
	_host_alias="${1:-github.com}"
	_timeout_secs="${2:-5}"

	# Use timeout to prevent hanging (handle GNU timeout vs macOS)
	_result=""
	if command -v timeout >/dev/null 2>&1; then
		_result=$(timeout "${_timeout_secs}" ssh -o BatchMode=yes -o StrictHostKeyChecking=accept-new \
			-T "git@${_host_alias}" 2>&1) || true
	elif command -v gtimeout >/dev/null 2>&1; then
		# macOS with coreutils installed via homebrew
		_result=$(gtimeout "${_timeout_secs}" ssh -o BatchMode=yes -o StrictHostKeyChecking=accept-new \
			-T "git@${_host_alias}" 2>&1) || true
	else
		# Fallback: no timeout, just run directly with ConnectTimeout
		_result=$(ssh -o BatchMode=yes -o StrictHostKeyChecking=accept-new \
			-o ConnectTimeout="${_timeout_secs}" -T "git@${_host_alias}" 2>&1) || true
	fi

	if echo "${_result}" | grep -q "successfully authenticated"; then
		return 0
	fi
	return 1
}
