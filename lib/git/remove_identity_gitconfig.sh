#!/bin/sh
# lib/git/remove_identity_gitconfig.sh
# Remove git config file for a specific identity
#
# Required variables (set by main script):
#   GIT_SETUP_DRY_RUN     - Boolean for dry-run mode
#
# Required functions:
#   _gs_print_*() - from lib/output.sh
#   _gs_create_backup() - from lib/backup.sh

# Source guard - only load once
case "${_GS_SOURCED_LIBS-}" in
*:remove_identity_gitconfig:*) return 0 2>/dev/null || exit 0 ;;
esac
_GS_SOURCED_LIBS="${_GS_SOURCED_LIBS-}:remove_identity_gitconfig:"

# Remove git config file for a specific identity
# Usage: _gs_remove_identity_gitconfig "context"
_gs_remove_identity_gitconfig() {
	_context="$1"
	_dry_run="${GIT_SETUP_DRY_RUN:-false}"
	_config_file="${HOME}/.gitconfig-${_context}"

	if [ "${_dry_run}" = "true" ]; then
		_gs_print_dry "Would remove git config: ${_config_file}"
		return 0
	fi

	if [ -f "${_config_file}" ]; then
		_gs_create_backup "${_config_file}" "gitconfig-${_context}"
		rm -f "${_config_file}"
		_gs_print_success "Removed git config: ${_config_file}"
	fi
}
