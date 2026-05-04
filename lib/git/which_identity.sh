#!/bin/sh
# lib/git/which_identity.sh
# Determine which identity applies to a directory
#
# Required variables (set by main script):
#   GIT_SETUP_USE_COLOR   - Boolean for color output
#
# Required functions:
#   _gs_print_*() - from lib/output.sh
#   _gs_load_identity_state() - from lib/state.sh
#   _gs_get_all_contexts() - from lib/state.sh

# Source guard - only load once
case "${_GS_SOURCED_LIBS-}" in
*:which_identity:*) return 0 2>/dev/null || exit 0 ;;
esac
_GS_SOURCED_LIBS="${_GS_SOURCED_LIBS-}:which_identity:"

# Determine which identity applies to a directory
# Usage: _gs_which_identity [directory]
_gs_which_identity() {
	_dir="${1:-${PWD}}"
	_use_color="${GIT_SETUP_USE_COLOR:-true}"

	# Check if in a git repo
	if ! git -C "${_dir}" rev-parse --git-dir >/dev/null 2>&1; then
		_gs_print_info "Not in a git repository"
		_gs_print_info "Showing what identity would be used if this were a repo..."
	fi

	_email=$(git -C "${_dir}" config user.email 2>/dev/null) || _email=""
	_name=$(git -C "${_dir}" config user.name 2>/dev/null) || _name=""
	_signing_key=$(git -C "${_dir}" config user.signingkey 2>/dev/null) || _signing_key=""

	if [ -n "${_email}" ]; then
		# Find which context this matches
		_matched_ctx=""
		_all_contexts=$(_gs_get_all_contexts)

		# Iterate over newline-separated contexts
		_old_ifs="${IFS}"
		IFS='
'
		for _ctx in ${_all_contexts}; do
			[ -z "${_ctx}" ] && continue
			_cfg="${HOME}/.gitconfig-${_ctx}"
			if [ -f "${_cfg}" ]; then
				_cfg_email=$(git config -f "${_cfg}" user.email 2>/dev/null) || _cfg_email=""
				if [ "${_email}" = "${_cfg_email}" ]; then
					_matched_ctx="${_ctx}"
					break
				fi
			fi
		done
		IFS="${_old_ifs}"

		printf '\n'
		if [ -n "${_matched_ctx}" ]; then
			if [ "${_use_color}" = "true" ]; then
				printf '  Identity: \033[36m%s\033[0m\n' "${_matched_ctx}"
			else
				printf '  Identity: %s\n' "${_matched_ctx}"
			fi
		fi
		printf '  Name:     %s\n' "${_name}"
		printf '  Email:    %s\n' "${_email}"
		if [ -n "${_signing_key}" ]; then
			printf '  Sign Key: %s\n' "${_signing_key}"
		fi

		# Show which host to use for cloning
		if [ -n "${_matched_ctx}" ]; then
			_state=$(_gs_load_identity_state "${_matched_ctx}")
			# Extract default= value (portable, no Perl regex needed)
			_is_def=$(echo "${_state}" | sed -n 's/.*default=\([^ ]*\).*/\1/p' 2>/dev/null) || _is_def=""
			[ "${_is_def}" = "${_state}" ] && _is_def=""

			printf '\n'
			if [ "${_is_def}" = "true" ]; then
				printf '  Clone with: git@github.com:user/repo.git\n'
			else
				printf '  Clone with: git@github-%s:user/repo.git\n' "${_matched_ctx}"
			fi
		fi
	else
		_gs_print_warn "No git identity configured for this directory"
		_gs_print_info "Directory: ${_dir}"
	fi
}
