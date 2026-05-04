#!/bin/sh
# lib/git/fix_remotes.sh
# Migrate git remotes from HTTPS to SSH
#
# Required variables (set by main script):
#   GIT_SETUP_DRY_RUN     - Boolean for dry-run mode
#   GIT_SETUP_USE_COLOR   - Boolean for color output
#
# Required functions:
#   _gs_print_*() - from lib/output.sh
#   _gs_mktemp_tracked() - from main script (temp file management)
#   _gs_load_identity_state() - from lib/state.sh
#   _gs_get_all_contexts() - from lib/state.sh

# Source guard - only load once
case "${_GS_SOURCED_LIBS-}" in
*:fix_remotes:*) return 0 2>/dev/null || exit 0 ;;
esac
_GS_SOURCED_LIBS="${_GS_SOURCED_LIBS-}:fix_remotes:"

# Migrate git remotes from HTTPS to SSH
# Usage: _gs_fix_remotes [search_directory]
_gs_fix_remotes() {
	_search_dir="${1:-${PWD}}"
	_dry_run="${GIT_SETUP_DRY_RUN:-false}"
	_use_color="${GIT_SETUP_USE_COLOR:-true}"

	_gs_print_header "Fix Git Remotes for SSH"

	_gs_print_info "Searching for git repositories in: ${_search_dir}"
	printf '\n'

	_found=0
	_fixed=0

	# Use temp file to track counts across subshell
	_counts_file=$(_gs_mktemp_tracked) || _counts_file=""
	[ -z "${_counts_file}" ] && { _gs_print_error "Failed to create temp file"; return 1; }
	echo "0|0" >"${_counts_file}"

	# Find all .git directories
	find "${_search_dir}" -maxdepth 4 -type d -name ".git" 2>/dev/null | while IFS= read -r _git_dir; do
		[ -z "${_git_dir}" ] && continue
		_repo_dir="${_git_dir%/.git}"

		# Read current counts
		_cur=$(cat "${_counts_file}" 2>/dev/null) || _cur="0|0"
		_found="${_cur%|*}"
		_fixed="${_cur#*|}"
		_found=$((_found + 1))

		# Check remotes
		_origin_url=$(git -C "${_repo_dir}" remote get-url origin 2>/dev/null) || _origin_url=""

		case "${_origin_url}" in
		https://github.com/*)
			# Convert to SSH - replace https://github.com/ with git@github.com:
			_ssh_url=$(echo "${_origin_url}" | sed 's|https://github.com/|git@github.com:|')

			# Determine which identity should be used based on directory
			_identity_host="github.com" # default

			# Check if this dir matches any identity's code_dir
			_all_contexts=$(_gs_get_all_contexts)
			_old_ifs="${IFS}"
			IFS=':'
			for _ctx in ${_all_contexts}; do
				[ -z "${_ctx}" ] && continue
				_state=$(_gs_load_identity_state "${_ctx}")
				if [ -n "${_state}" ]; then
					# Extract dir= value (portable, no Perl regex needed)
					_ctx_dir=$(echo "${_state}" | sed -n 's/.*dir=\([^ ]*\).*/\1/p')
					[ "${_ctx_dir}" = "${_state}" ] && _ctx_dir=""
					[ "${_ctx_dir}" = "default" ] && _ctx_dir=""

					# Expand ~ (only use dir when non-empty)
					if [ -n "${_ctx_dir}" ]; then
						case "${_ctx_dir}" in
						"~/"*) _ctx_dir="${HOME}/${_ctx_dir#\~/}" ;;
						"~") _ctx_dir="${HOME}" ;;
						esac
					fi

					# Check if repo is under this context's directory
					if [ -n "${_ctx_dir}" ]; then
						case "${_repo_dir}" in
						"${_ctx_dir}"*)
							# Check if this is the default (portable extraction)
							_is_def=$(echo "${_state}" | sed -n 's/.*default=\([^ ]*\).*/\1/p')
							[ "${_is_def}" = "${_state}" ] && _is_def=""
							if [ "${_is_def}" != "true" ]; then
								_identity_host="github-${_ctx}"
							fi
							break
							;;
						esac
					fi
				fi
			done
			IFS="${_old_ifs}"

			# Replace github.com with the identity host
			_new_url=$(echo "${_ssh_url}" | sed "s|git@github.com:|git@${_identity_host}:|")

			# Replace $HOME with ~ for display
			_display_dir=$(echo "${_repo_dir}" | sed "s|^${HOME}|~|")

			if [ "${_use_color}" = "true" ]; then
				printf '  \033[36m%s\033[0m\n' "${_display_dir}"
				printf '    \033[31m%s\033[0m\n' "${_origin_url}"
				printf '    \033[32m→ %s\033[0m\n' "${_new_url}"
			else
				printf '  %s\n' "${_display_dir}"
				printf '    %s\n' "${_origin_url}"
				printf '    → %s\n' "${_new_url}"
			fi

			if [ "${_dry_run}" != "true" ]; then
				git -C "${_repo_dir}" remote set-url origin "${_new_url}"
				_fixed=$((_fixed + 1))
			else
				_gs_print_dry "Would update remote"
			fi
			printf '\n'
			;;
		esac

		# Update counts
		echo "${_found}|${_fixed}" >"${_counts_file}"
	done

	# Read final counts
	_final=$(cat "${_counts_file}" 2>/dev/null || echo "0|0")
	_found="${_final%|*}"
	_fixed="${_final#*|}"

	printf '\n'
	_gs_print_info "Found ${_found} repositories, fixed ${_fixed} remotes"
}
