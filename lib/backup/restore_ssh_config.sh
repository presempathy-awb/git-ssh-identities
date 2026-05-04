#!/bin/sh
# Restore SSH config from latest backup
# Dependencies: print_info.sh, print_error.sh, print_success.sh, print_dry.sh, get_latest_backup.sh, get_file_mtime_human.sh, prompt_yn.sh

# Usage: _gs_restore_ssh_config
_gs_restore_ssh_config() {
	_ssh_config="${GIT_SETUP_SSH_CONFIG:-${HOME}/.ssh/config}"
	_dry_run="${GIT_SETUP_DRY_RUN:-false}"

	_latest_ssh=$(_gs_get_latest_backup "ssh_config")

	if [ -z "${_latest_ssh}" ]; then
		_gs_print_error "No SSH config backup found"
		return 1
	fi

	_gs_print_info "Latest SSH config backup: ${_latest_ssh}"
	_created=$(_gs_get_file_mtime_human "${_latest_ssh}")
	printf "  Created: %s\n" "${_created}"

	if ! _gs_prompt_yn "Restore SSH config?"; then
		return 0
	fi

	if [ "${_dry_run}" = "true" ]; then
		_gs_print_dry "Would restore ${_latest_ssh} -> ${_ssh_config}"
	else
		if ! cp "${_latest_ssh}" "${_ssh_config}"; then
			_gs_print_error "Failed to restore SSH config"
			return 1
		fi
		_gs_print_success "Restored SSH config"
	fi
}
