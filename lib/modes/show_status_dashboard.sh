#!/bin/sh
# lib/modes/show_status_dashboard.sh - Show status dashboard with quick connection tests (POSIX sh)
#
# Required variables (set by main script):
#   GIT_SETUP_SSH_CONFIG  - Path to SSH config file
#   GIT_SETUP_USE_COLOR   - Boolean for color output
#
# Required functions from other lib files:
#   _gs_print_header, _gs_print_warn, _gs_print_info
#   _gs_get_all_contexts, _gs_test_github_auth
#   _gs_fix_failed_connections, _gs_prompt_yn

# Source guard - only load once
case "${_GS_SOURCED_LIBS-}" in
*:show_status_dashboard:*) return 0 2>/dev/null || exit 0 ;;
esac
_GS_SOURCED_LIBS="${_GS_SOURCED_LIBS-}:show_status_dashboard:"

# Show status dashboard with quick connection tests
# Usage: _gs_show_status_dashboard
_gs_show_status_dashboard() {
	_ssh_config="${GIT_SETUP_SSH_CONFIG:-${HOME}/.ssh/config}"
	_use_color="${GIT_SETUP_USE_COLOR:-true}"

	_gs_print_header "SSH Identity Status Dashboard"

	_all_contexts=$(_gs_get_all_contexts) || _all_contexts=""

	# Count contexts (get_all_contexts returns one per line)
	_total=0
	if [ -n "${_all_contexts}" ]; then
		_old_ifs="${IFS}"
		IFS='
'
		for _ctx in ${_all_contexts}; do
			[ -n "${_ctx}" ] && _total=$((_total + 1))
		done
		IFS="${_old_ifs}"
	fi

	if [ "${_total}" -eq 0 ]; then
		_gs_print_warn "No identities configured"
		_gs_print_info "Run './git-setup.sh' to set up identities"
		return 0
	fi

	_gs_ensure_global_gpg_format_ssh

	# Quick connection tests
	printf 'Testing connections...\n'
	printf '\n'

	_working=0
	_failed=0

	_old_ifs="${IFS}"
	IFS='
'
	for _ctx in ${_all_contexts}; do
		[ -z "${_ctx}" ] && continue

		_host_alias=""
		_key_path=""

		# Get host alias from SSH config (guard redirection for set -e when file missing)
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
							_host_alias=$(echo "${_line}" | awk '{print $2}') || _host_alias=""
							;;
						*IdentityFile\ *)
							_key_path=$(echo "${_line}" | sed 's/.*IdentityFile[[:space:]]*//') || _key_path=""
							_key_path=$(echo "${_key_path}" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//') || _key_path=""
							;;
						esac
					fi
					;;
				esac
			done <"${_ssh_config}"
		fi

		if _gs_test_github_auth "${_host_alias}" 5; then
			_status_icon="✓"
			_status_color="32" # green
			_working=$((_working + 1))
		else
			_status_icon="✗"
			_status_color="31" # red
			_failed=$((_failed + 1))
		fi

		_is_default=""
		if [ "${_host_alias}" = "github.com" ]; then
			_is_default=" [DEFAULT]"
		fi

		# Guard: key_path can be corrupted if prompt text was captured (now fixed: prompts → stderr)
		case "${_key_path}" in
		*Select*|*identity:*|*Reuse*|*Generate*|*"Enter number"*|*"[1]"*)
			_key_name="(fix with ./git-setup.sh --wizard)"
			;;
		*)
			_key_name=$(basename "${_key_path}" 2>/dev/null || echo "(unknown)")
			;;
		esac

		if [ "${_use_color}" = "true" ]; then
			printf '  \033[%sm%s\033[0m %s%s\n' "${_status_color}" "${_status_icon}" "${_ctx}" "${_is_default}"
			printf '    Host: \033[33m%s\033[0m | Key: %s\n' "${_host_alias:-unknown}" "${_key_name}"
		else
			printf '  %s %s%s\n' "${_status_icon}" "${_ctx}" "${_is_default}"
			printf '    Host: %s | Key: %s\n' "${_host_alias:-unknown}" "${_key_name}"
		fi
	done
	IFS="${_old_ifs}"

	printf '\n'
	printf '━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n'
	if [ "${_use_color}" = "true" ]; then
		printf '  Total: %s | \033[32mWorking: %s\033[0m | \033[31mFailed: %s\033[0m\n' "${_total}" "${_working}" "${_failed}"
	else
		printf '  Total: %s | Working: %s | Failed: %s\n' "${_total}" "${_working}" "${_failed}"
	fi

	# Current directory identity
	printf '\n'
	_gs_print_info "Current directory identity:"
	_current_email=$(git config user.email 2>/dev/null) || _current_email=""
	_current_name=$(git config user.name 2>/dev/null) || _current_name=""
	if [ -n "${_current_email}" ]; then
		printf '  Name:  %s\n' "${_current_name}"
		printf '  Email: %s\n' "${_current_email}"
	else
		printf '  (not in a git repository or no identity configured)\n'
	fi

	# Offer to fix failed connections (re-upload keys via saved PATs) when interactive
	if [ "${_failed}" -gt 0 ] && [ -t 0 ]; then
		printf '\n'
		if _gs_prompt_yn "Re-upload SSH keys for failed identities? (uses saved PATs from .env)" "y"; then
			printf '\n'
			_gs_fix_failed_connections
		fi
	fi
}
