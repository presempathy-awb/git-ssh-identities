#!/bin/sh
# Interactive restore from backup (full restore mode)
# Dependencies: print_header.sh, print_error.sh, print_success.sh, list_backups.sh, get_latest_backup.sh, restore_ssh_config.sh, restore_git_config.sh

# Usage: _gs_restore_latest_backup
_gs_restore_latest_backup() {
	_gs_print_header "Restore from Backup"

	_backup_dir="${GIT_SETUP_BACKUP_DIR:-${HOME}/.ssh/.backups}"

	# List available backups
	printf "Available backups:\n\n"
	if ! _gs_list_backups 20; then
		_gs_print_error "No backups found in ${_backup_dir}"
		return 1
	fi
	printf "\n"

	# Find latest backups
	_latest_ssh=$(_gs_get_latest_backup "ssh_config")
	_latest_git=$(_gs_get_latest_backup "gitconfig")

	if [ -z "${_latest_ssh}" ] && [ -z "${_latest_git}" ]; then
		_gs_print_error "No config backups found in ${_backup_dir}"
		return 1
	fi

	if [ -n "${_latest_ssh}" ]; then
		_gs_restore_ssh_config
	fi

	if [ -n "${_latest_git}" ]; then
		_gs_restore_git_config
	fi

	_gs_print_success "Restore complete"
}
