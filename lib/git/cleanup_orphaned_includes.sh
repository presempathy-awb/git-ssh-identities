#!/bin/sh
# lib/git/cleanup_orphaned_includes.sh
# Clean up orphaned conditional includes (pointing to nonexistent files)
#
# Required variables (set by main script):
#   GIT_SETUP_GIT_CONFIG  - Path to global gitconfig (e.g., ~/.gitconfig)
#   GIT_SETUP_DRY_RUN     - Boolean for dry-run mode
#
# Required functions:
#   _gs_print_*() - from lib/output.sh
#   _gs_mktemp_tracked() - from main script (temp file management)

# Source guard - only load once
case "${_GS_SOURCED_LIBS-}" in
*:cleanup_orphaned_includes:*) return 0 2>/dev/null || exit 0 ;;
esac
_GS_SOURCED_LIBS="${_GS_SOURCED_LIBS-}:cleanup_orphaned_includes:"

# Clean up orphaned conditional includes (pointing to nonexistent files)
# Usage: _gs_cleanup_orphaned_includes
_gs_cleanup_orphaned_includes() {
	_git_config="${GIT_SETUP_GIT_CONFIG:-${HOME}/.gitconfig}"
	_dry_run="${GIT_SETUP_DRY_RUN:-false}"

	_gs_print_header "Cleaning Up Orphaned Includes"

	if [ ! -f "${_git_config}" ]; then
		_gs_print_info "No global gitconfig found"
		return 0
	fi

	# Get all includeIf sections from global config
	_includes=$(git config --global --get-regexp '^includeIf\..*\.path$' 2>/dev/null) || true

	if [ -z "${_includes}" ]; then
		_gs_print_info "No conditional includes found in gitconfig"
		return 0
	fi

	_removed=0
	_checked=0

	# Store orphaned keys in a temp file to avoid subshell variable issues
	_orphan_keys_file=$(_gs_mktemp_tracked) || _orphan_keys_file=""
	[ -z "${_orphan_keys_file}" ] && { _gs_print_error "Failed to create temp file"; return 1; }

	echo "${_includes}" | while IFS= read -r _line; do
		[ -z "${_line}" ] && continue

		# Line format: includeIf.gitdir:/path/.path /home/user/.gitconfig-context
		_key="${_line%% *}"
		_config_path="${_line#* }"

		# Expand ~ in path
		case "${_config_path}" in
		"~/"*) _config_path="${HOME}/${_config_path#\~/}" ;;
		"~") _config_path="${HOME}" ;;
		esac

		if [ ! -f "${_config_path}" ]; then
			echo "${_key}|${_config_path}" >>"${_orphan_keys_file}"
		else
			_gs_print_info "  OK: ${_config_path}"
		fi
	done

	# Count checked items
	_checked=$(echo "${_includes}" | grep -c '.' || true)

	# Process orphaned includes outside the subshell
	if [ -f "${_orphan_keys_file}" ] && [ -s "${_orphan_keys_file}" ]; then
		while IFS='|' read -r _key _config_path; do
			[ -z "${_key}" ] && continue

			if [ "${_dry_run}" = "true" ]; then
				_gs_print_dry "Would remove orphaned include: ${_key} -> ${_config_path}"
			else
				if git config --global --unset "${_key}" 2>/dev/null; then
					_gs_print_success "Removed orphaned include: ${_config_path}"
					_removed=$((_removed + 1))
				else
					_gs_print_warn "Failed to remove: ${_key}"
				fi
			fi
		done <"${_orphan_keys_file}"
	fi

	printf '\n'
	_gs_print_info "Checked ${_checked} include(s)"
	if [ "${_removed}" -gt 0 ] || [ "${_dry_run}" = "true" ]; then
		_gs_print_success "Removed ${_removed} orphaned include(s)"
	else
		_gs_print_success "No orphaned includes found"
	fi
}
