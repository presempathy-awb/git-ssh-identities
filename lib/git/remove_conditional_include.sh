#!/bin/sh
# lib/git/remove_conditional_include.sh
# Remove conditional include for a context
#
# Required variables (set by main script):
#   GIT_SETUP_GIT_CONFIG  - Path to global gitconfig (e.g., ~/.gitconfig)
#   GIT_SETUP_DRY_RUN     - Boolean for dry-run mode
#
# Required functions:
#   _gs_print_*() - from lib/output.sh
#   _gs_create_backup() - from lib/backup.sh

# Source guard - only load once
case "${_GS_SOURCED_LIBS-}" in
*:remove_conditional_include:*) return 0 2>/dev/null || exit 0 ;;
esac
_GS_SOURCED_LIBS="${_GS_SOURCED_LIBS-}:remove_conditional_include:"

# Remove conditional include for a context
# Usage: _gs_remove_conditional_include "context"
_gs_remove_conditional_include() {
	_context="$1"
	_git_config="${GIT_SETUP_GIT_CONFIG:-${HOME}/.gitconfig}"
	_dry_run="${GIT_SETUP_DRY_RUN:-false}"
	_config_file="${HOME}/.gitconfig-${_context}"

	if [ "${_dry_run}" = "true" ]; then
		_gs_print_dry "Would remove conditional include for '${_context}'"
		return 0
	fi

	if [ ! -f "${_git_config}" ]; then
		return 0
	fi

	_gs_create_backup "${_git_config}" "gitconfig"

	# Find all includeIf entries that point to our config file and remove them
	_removed=false

	# Get all includeIf sections from global config
	_includes=$(git config --global --get-regexp '^includeIf\..*\.path$' 2>/dev/null) || true

	echo "${_includes}" | while IFS= read -r _line; do
		[ -z "${_line}" ] && continue
		# Line format: includeIf.gitdir:/path/.path /home/user/.gitconfig-context
		_key="${_line%% *}"
		_value="${_line#* }"

		# Check if this include points to our context's config file
		case "${_value}" in
		"${_config_file}" | *".gitconfig-${_context}")
			# Remove the section key (e.g., includeIf.gitdir:/path/.path)
			if git config --global --unset "${_key}" 2>/dev/null; then
				_removed=true
				_gs_print_debug "Removed includeIf entry: ${_key}"
			fi
			;;
		esac
	done

	# Note: $_removed won't persist outside the pipe subshell,
	# so we check for the config file removal differently
	_check_includes=$(git config --global --get-regexp '^includeIf\..*\.path$' 2>/dev/null | grep -c "\.gitconfig-${_context}" || true)
	if [ "${_check_includes:-0}" -eq 0 ]; then
		_gs_print_success "Removed conditional include for '${_context}'"
	else
		_gs_print_info "No conditional include found for '${_context}'"
	fi
}
