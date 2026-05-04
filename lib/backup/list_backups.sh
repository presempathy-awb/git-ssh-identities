#!/bin/sh
# List all backups
# Dependencies: print_warn.sh

# Usage: _gs_list_backups [limit]
_gs_list_backups() {
	_limit="${1:-20}"
	_backup_dir="${GIT_SETUP_BACKUP_DIR:-${HOME}/.ssh/.backups}"

	if [ ! -d "${_backup_dir}" ]; then
		_gs_print_warn "No backup directory found at ${_backup_dir}"
		return 1
	fi

	ls -lt "${_backup_dir}"/ 2>/dev/null | head -"${_limit}"
}
