#!/bin/sh
# lib/github/get_github_username.sh - Get GitHub username from token (POSIX sh)
# Source this file after output.sh
#
# Required functions:
#   _gs_print_debug() - from lib/output.sh

# Source guard - only load once
case "${_GS_SOURCED_LIBS-}" in
*:get_github_username:*) return 0 2>/dev/null || exit 0 ;;
esac
_GS_SOURCED_LIBS="${_GS_SOURCED_LIBS-}:get_github_username:"

# ═══════════════════════════════════════════════════════════════════════════════
# GITHUB API - GET USERNAME
# ═══════════════════════════════════════════════════════════════════════════════

# Get GitHub username from token
# Usage: username=$(_gs_get_github_username "$token")
_gs_get_github_username() {
	_token="$1"

	# Capture both response and HTTP code for better error handling
	_response=$(curl -s -w "\n%{http_code}" --connect-timeout 10 --max-time 30 \
		-H "Authorization: Bearer ${_token}" \
		-H "Accept: application/vnd.github+json" \
		https://api.github.com/user 2>/dev/null) || {
		_gs_print_debug "curl failed to connect to GitHub API"
		return 1
	}

	_http_code=$(echo "${_response}" | tail -n1)
	_body=$(echo "${_response}" | sed '$d')

	if [ "${_http_code}" != "200" ]; then
		_gs_print_debug "GitHub API returned HTTP ${_http_code}"
		return 1
	fi

	echo "${_body}" | grep '"login"' | sed 's/.*"login": "\([^"]*\)".*/\1/' || true
}
