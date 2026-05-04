#!/bin/sh
# lib/git/add_conditional_include.sh
# Add conditional include to global gitconfig
#
# Required variables (set by main script):
#   GIT_SETUP_GIT_CONFIG  - Path to global gitconfig (e.g., ~/.gitconfig)
#   GIT_SETUP_BACKUP_DIR  - Path to backup directory
#   GIT_SETUP_DRY_RUN     - Boolean for dry-run mode
#
# Required functions:
#   _gs_print_*() - from lib/output.sh
#   _gs_create_backup() - from lib/backup.sh

# Source guard - only load once
case "${_GS_SOURCED_LIBS-}" in
*:add_conditional_include:*) return 0 2>/dev/null || exit 0 ;;
esac
_GS_SOURCED_LIBS="${_GS_SOURCED_LIBS-}:add_conditional_include:"

# Add conditional include to global gitconfig
# Usage: _gs_add_conditional_include "context" "/path/to/code/dir"
_gs_add_conditional_include() {
	_context="$1"
	_code_dir="$2"
	_git_config="${GIT_SETUP_GIT_CONFIG:-${HOME}/.gitconfig}"
	_dry_run="${GIT_SETUP_DRY_RUN:-false}"
	_config_file="${HOME}/.gitconfig-${_context}"

	# Skip if no directory (default identity has no dir-based include)
	if [ -z "${_code_dir}" ] || [ "${_code_dir}" = "default" ]; then
		return 0
	fi

	# Ensure path ends with /
	case "${_code_dir}" in
	*/) ;; # Already ends with /
	*) _code_dir="${_code_dir}/" ;;
	esac

	# Expand ~ to $HOME for absolute path (git requires absolute paths)
	case "${_code_dir}" in
	"~/"*) _code_dir="${HOME}/${_code_dir#\~/}" ;;
	"~") _code_dir="${HOME}" ;;
	esac

	# Check if this includeIf already exists using git config
	_existing_path=$(git config --global --get "includeIf.gitdir:${_code_dir}.path" 2>/dev/null) || _existing_path=""
	if [ -n "${_existing_path}" ]; then
		_gs_print_warn "Conditional include for '${_code_dir}' already exists (-> ${_existing_path})"
		return 0
	fi

	if [ "${_dry_run}" = "true" ]; then
		_gs_print_dry "Would add conditional include: ${_code_dir} -> ${_config_file}"
		return 0
	fi

	# Ensure gitconfig exists with proper permissions
	if [ ! -f "${_git_config}" ]; then
		touch "${_git_config}" && chmod 644 "${_git_config}"
	fi

	# Backup gitconfig
	_gs_create_backup "${_git_config}" "gitconfig"

	# Use git config to add the includeIf (handles escaping and formatting)
	if ! git config --global "includeIf.gitdir:${_code_dir}.path" "${_config_file}"; then
		_gs_print_error "Failed to add conditional include to ${_git_config}"
		return 1
	fi

	# Validate the config is still parseable
	if ! git config --global --list >/dev/null 2>&1; then
		_gs_print_error "Global gitconfig is invalid after modification!"
		_gs_print_info "Restoring from backup..."
		_backup_dir="${GIT_SETUP_BACKUP_DIR:-${HOME}/.ssh/.backups}"
		_latest_backup=$(ls -t "${_backup_dir}"/gitconfig_* 2>/dev/null | head -1) || _latest_backup=""
		if [ -n "${_latest_backup}" ]; then
			cp "${_latest_backup}" "${_git_config}"
		fi
		return 1
	fi

	_gs_print_success "Added conditional include for '${_code_dir}' -> ${_config_file}"
}
