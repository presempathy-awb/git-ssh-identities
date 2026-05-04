#!/bin/sh
# Get the latest backup file for a given name prefix
# No dependencies

# Usage: latest=$(_gs_get_latest_backup "ssh_config")
_gs_get_latest_backup() {
	_backup_name="$1"
	_backup_dir="${GIT_SETUP_BACKUP_DIR:-${HOME}/.ssh/.backups}"

	[ -z "${_backup_name}" ] && return 0
	[ ! -d "${_backup_dir}" ] && return 0
	ls -t "${_backup_dir}/${_backup_name}_"* 2>/dev/null | head -1 || true
}
