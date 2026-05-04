#!/bin/sh
# Restore Git config from latest backup
# Dependencies: print_info.sh, print_error.sh, print_success.sh, print_dry.sh, get_latest_backup.sh, get_file_mtime_human.sh, prompt_yn.sh

# Usage: _gs_restore_git_config
_gs_restore_git_config() {
	_git_config="${GIT_SETUP_GIT_CONFIG:-${HOME}/.gitconfig}"
	_dry_run="${GIT_SETUP_DRY_RUN:-false}"

	_latest_git=$(_gs_get_latest_backup "gitconfig")

	if [ -z "${_latest_git}" ]; then
		_gs_print_error "No Git config backup found"
		return 1
	fi

	_gs_print_info "Latest Git config backup: ${_latest_git}"
	_created=$(_gs_get_file_mtime_human "${_latest_git}")
	printf "  Created: %s\n" "${_created}"

	if ! _gs_prompt_yn "Restore Git config?"; then
		return 0
	fi

	if [ "${_dry_run}" = "true" ]; then
		_gs_print_dry "Would restore ${_latest_git} -> ${_git_config}"
	else
		if ! cp "${_latest_git}" "${_git_config}"; then
			_gs_print_error "Failed to restore Git config"
			return 1
		fi
		_gs_print_success "Restored Git config"
	fi
}
