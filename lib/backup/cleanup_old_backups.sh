#!/bin/sh
# Delete old backups, keeping the most recent N
# Dependencies: print_dry.sh, print_info.sh

# Usage: _gs_cleanup_old_backups "ssh_config" 5
_gs_cleanup_old_backups() {
	_backup_name="$1"
	_keep="${2:-10}"
	_backup_dir="${GIT_SETUP_BACKUP_DIR:-${HOME}/.ssh/.backups}"
	_dry_run="${GIT_SETUP_DRY_RUN:-false}"

	# Validate keep value (POSIX numeric check)
	case "${_keep}" in
	'' | *[!0-9]*)
		_keep=10
		;;
	esac

	_count=$(ls -1 "${_backup_dir}/${_backup_name}_"* 2>/dev/null | wc -l | tr -d ' ') || _count=0

	if [ -z "${_count}" ] || [ "${_count}" -le "${_keep}" ]; then
		return 0
	fi

	_to_delete=$((_count - _keep))

	if [ "${_dry_run}" = "true" ]; then
		_gs_print_dry "Would delete ${_to_delete} old backups for ${_backup_name}"
		return 0
	fi

	# POSIX: avoid `tail -n +N`
	if [ "${_keep}" -eq 0 ]; then
		ls -1t "${_backup_dir}/${_backup_name}_"* 2>/dev/null | while IFS= read -r _old_backup; do
			rm -f "${_old_backup}" 2>/dev/null
		done
	else
		ls -1t "${_backup_dir}/${_backup_name}_"* 2>/dev/null | sed "1,${_keep}d" | while IFS= read -r _old_backup; do
			rm -f "${_old_backup}" 2>/dev/null
		done
	fi

	_gs_print_info "Cleaned ${_to_delete} old backups for ${_backup_name}"
}
