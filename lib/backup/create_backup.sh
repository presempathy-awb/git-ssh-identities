#!/bin/sh
# Create a backup of a file
# Dependencies: print_info.sh, print_warn.sh, print_dry.sh, print_debug.sh

# Usage: _gs_create_backup "/path/to/file" "backup_name"
_gs_create_backup() {
	_file="$1"
	_backup_name="$2"
	_backup_dir="${GIT_SETUP_BACKUP_DIR:-${HOME}/.ssh/.backups}"
	_dry_run="${GIT_SETUP_DRY_RUN:-false}"

	if [ ! -f "${_file}" ]; then
		return 0
	fi

	_timestamp=$(date +%Y%m%d_%H%M%S)
	_backup_file="${_backup_dir}/${_backup_name}_${_timestamp}"

	if [ "${_dry_run}" = "true" ]; then
		_gs_print_dry "Would backup ${_file} -> ${_backup_file}"
		return 0
	fi

	# Ensure backup directory exists
	if [ ! -d "${_backup_dir}" ] && ! mkdir -p "${_backup_dir}"; then
		_gs_print_warn "Failed to create backup directory: ${_backup_dir}"
		return 1
	fi

	if ! cp "${_file}" "${_backup_file}"; then
		_gs_print_warn "Failed to create backup: ${_backup_file}"
		return 1
	fi
	_gs_print_info "Backed up: ${_file} -> ${_backup_file}"

	# Clean old backups (keep last 10)
	_count=$(ls -1 "${_backup_dir}/${_backup_name}_"* 2>/dev/null | wc -l | tr -d ' ') || _count=0
	if [ -n "${_count}" ] && [ "${_count}" -gt 10 ]; then
		# POSIX: avoid `tail -n +11`
		ls -1t "${_backup_dir}/${_backup_name}_"* 2>/dev/null | sed '1,10d' | while IFS= read -r _old_backup; do
			rm -f "${_old_backup}" 2>/dev/null
		done
		_gs_print_debug "Cleaned old backups for ${_backup_name}"
	fi
}
