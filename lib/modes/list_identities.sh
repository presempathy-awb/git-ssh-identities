#!/bin/sh
# lib/modes/list_identities.sh - List all configured SSH identities (POSIX sh)
#
# Required variables (set by main script):
#   GIT_SETUP_SSH_CONFIG  - Path to SSH config file
#   GIT_SETUP_USE_COLOR   - Boolean for color output
#
# Required functions from other lib files:
#   _gs_print_header, _gs_print_warn, _gs_print_info
#   _gs_mktemp_tracked

# Source guard - only load once
case "${_GS_SOURCED_LIBS-}" in
*:list_identities:*) return 0 2>/dev/null || exit 0 ;;
esac
_GS_SOURCED_LIBS="${_GS_SOURCED_LIBS-}:list_identities:"

# List all configured SSH identities
# Usage: _gs_list_identities
_gs_list_identities() {
	_ssh_config="${GIT_SETUP_SSH_CONFIG:-${HOME}/.ssh/config}"
	_use_color="${GIT_SETUP_USE_COLOR:-true}"

	_gs_print_header "Configured SSH Identities"

	if [ ! -f "${_ssh_config}" ]; then
		_gs_print_warn "No SSH config found at ${_ssh_config}"
		return 1
	fi

	# Find all ANDZSH managed entries - store in temp file
	_contexts_file=$(_gs_mktemp_tracked) || _contexts_file=""
	[ -z "${_contexts_file}" ] && { _gs_print_warn "Failed to create temp file"; return 1; }
	while IFS= read -r _line; do
		# Match "# GIT_IDENTITIES:context:START" pattern
		case "${_line}" in
		"# GIT_IDENTITIES:"*":START")
			# Extract context name
			_ctx=$(echo "${_line}" | sed 's/^# GIT_IDENTITIES://;s/:START$//') || _ctx=""
			echo "${_ctx}" >>"${_contexts_file}"
			;;
		esac
	done <"${_ssh_config}"

	_ctx_count=0
	if [ -f "${_contexts_file}" ]; then
		_ctx_count=$(wc -l <"${_contexts_file}" | tr -d ' ')
	fi

	if [ "${_ctx_count:-0}" -eq 0 ]; then
		_gs_print_warn "No git-identities-managed identities found"
		_gs_print_info "Run './git-setup.sh' to set up identities"
		return 0
	fi

	while IFS= read -r _ctx; do
		[ -z "${_ctx}" ] && continue

		_config_file="${HOME}/.gitconfig-${_ctx}"
		_key_path=""
		_host_alias=""
		_is_default=""

		# Extract key path and host from ssh config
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
					*IdentityFile\ *)
						_key_path=$(echo "${_line}" | sed 's/.*IdentityFile[[:space:]]*//') || _key_path=""
						_key_path=$(echo "${_key_path}" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//') || _key_path=""
						;;
					Host\ *)
						_host_alias=$(echo "${_line}" | awk '{print $2}') || _host_alias=""
						if [ "${_host_alias}" = "github.com" ]; then
							_is_default=" (DEFAULT)"
						fi
						;;
					esac
				fi
				;;
			esac
		done <"${_ssh_config}"

		# Get git user info from identity config (use git config for proper parsing)
		_git_name=""
		_git_email=""
		if [ -f "${_config_file}" ]; then
			_git_name=$(git config -f "${_config_file}" user.name 2>/dev/null) || _git_name=""
			_git_email=$(git config -f "${_config_file}" user.email 2>/dev/null) || _git_email=""
		fi

		printf '\n'
		if [ "${_use_color}" = "true" ]; then
			printf '  \033[36m%s\033[0m%s\n' "${_ctx}" "${_is_default}"
			printf '    Host:       \033[33m%s\033[0m\n' "${_host_alias}"
			printf '    SSH Key:    %s\n' "${_key_path}"
			printf '    Git Config: %s\n' "${_config_file}"
			[ -n "${_git_name}" ] && printf '    Git Name:   %s\n' "${_git_name}"
			[ -n "${_git_email}" ] && printf '    Git Email:  %s\n' "${_git_email}"
			printf '    Clone with: \033[32mgit clone git@%s:user/repo.git\033[0m\n' "${_host_alias}"
		else
			printf '  %s%s\n' "${_ctx}" "${_is_default}"
			printf '    Host:       %s\n' "${_host_alias}"
			printf '    SSH Key:    %s\n' "${_key_path}"
			printf '    Git Config: %s\n' "${_config_file}"
			[ -n "${_git_name}" ] && printf '    Git Name:   %s\n' "${_git_name}"
			[ -n "${_git_email}" ] && printf '    Git Email:  %s\n' "${_git_email}"
			printf '    Clone with: git clone git@%s:user/repo.git\n' "${_host_alias}"
		fi
	done <"${_contexts_file}"
	printf '\n'
}
