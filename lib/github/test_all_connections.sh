#!/bin/sh
# lib/github/test_all_connections.sh - Test all configured GitHub connections (POSIX sh)
# Source this file after output.sh and test_github_auth.sh
#
# Required variables (set by main script):
#   GIT_SETUP_SSH_CONFIG  - Path to SSH config file
#   GIT_SETUP_USE_COLOR   - Boolean for color output
#
# Required functions:
#   _gs_print_*(), _gs_log_*() - from lib/output.sh
#   _gs_mktemp_tracked() - from main script
#   _gs_test_github_auth() - from lib/github/test_github_auth.sh

# Source guard - only load once
case "${_GS_SOURCED_LIBS-}" in
*:test_all_connections:*) return 0 2>/dev/null || exit 0 ;;
esac
_GS_SOURCED_LIBS="${_GS_SOURCED_LIBS-}:test_all_connections:"

# ═══════════════════════════════════════════════════════════════════════════════
# TEST ALL CONFIGURED CONNECTIONS
# ═══════════════════════════════════════════════════════════════════════════════

# Test all configured GitHub connections
# Usage: _gs_test_all_connections
_gs_test_all_connections() {
	_ssh_config="${GIT_SETUP_SSH_CONFIG:-${HOME}/.ssh/config}"
	_use_color="${GIT_SETUP_USE_COLOR:-true}"

	_gs_print_header "Testing GitHub Connections"

	if [ ! -f "${_ssh_config}" ]; then
		_gs_print_error "No SSH config found"
		return 1
	fi

	# Find all host aliases - store in temp file to avoid subshell issues
	_hosts_file=$(_gs_mktemp_tracked) || _hosts_file=""
	[ -z "${_hosts_file}" ] && { _gs_print_error "Failed to create temp file"; return 1; }
	while IFS= read -r _line; do
		# Match "Host github..." pattern using case
		case "${_line}" in
		Host\ github*)
			# Extract the host name (second word)
			_host=$(echo "${_line}" | awk '{print $2}') || _host=""
			if [ -n "${_host}" ]; then
				echo "${_host}" >>"${_hosts_file}"
			fi
			;;
		esac
	done <"${_ssh_config}"

	_host_count=0
	if [ -f "${_hosts_file}" ]; then
		_host_count=$(wc -l <"${_hosts_file}" | tr -d ' ')
	fi

	if [ "${_host_count:-0}" -eq 0 ]; then
		_gs_print_warn "No GitHub hosts found in SSH config"
		return 0
	fi

	_all_passed=true

	while IFS= read -r _host; do
		[ -z "${_host}" ] && continue
		printf '  Testing %s... ' "${_host}"
		if _gs_test_github_auth "${_host}" 10; then
			if [ "${_use_color}" = "true" ]; then
				printf '\033[32m✓ OK\033[0m\n'
			else
				printf 'OK\n'
			fi
		else
			if [ "${_use_color}" = "true" ]; then
				printf '\033[31m✗ FAILED\033[0m\n'
			else
				printf 'FAILED\n'
			fi
			_all_passed=false
		fi
	done <"${_hosts_file}"
	printf '\n'

	if [ "${_all_passed}" = "false" ]; then
		_gs_print_warn "Some connections failed. Check:"
		printf '  1. SSH key is added to GitHub account\n'
		printf '  2. SSH agent is running: eval "$(ssh-agent -s)"\n'
		printf '  3. Key is loaded: ssh-add -l\n'
	fi
}
