#!/bin/sh
# lib/modes/import_config.sh - Import identity configuration from backup (POSIX sh)
#
# Required variables (set by main script):
#   GIT_SETUP_SSH_DIR     - Path to SSH directory
#   GIT_SETUP_SSH_CONFIG  - Path to SSH config file
#   GIT_SETUP_GIT_CONFIG  - Path to global gitconfig
#   GIT_SETUP_STATE_FILE  - Path to state file
#   GIT_SETUP_DRY_RUN     - Boolean for dry-run mode
#
# Required functions from other lib files:
#   _gs_print_header, _gs_print_info, _gs_print_error, _gs_print_success, _gs_print_warn, _gs_print_dry
#   _gs_prompt, _gs_prompt_yn, _gs_create_backup

# Source guard - only load once
case "${_GS_SOURCED_LIBS-}" in
*:import_config:*) return 0 2>/dev/null || exit 0 ;;
esac
_GS_SOURCED_LIBS="${_GS_SOURCED_LIBS-}:import_config:"

# Import identity configuration from backup
# Usage: _gs_import_config [import_file]
_gs_import_config() {
	_import_file="${1-}"
	_ssh_config="${GIT_SETUP_SSH_CONFIG:-${HOME}/.ssh/config}"
	_git_config="${GIT_SETUP_GIT_CONFIG:-${HOME}/.gitconfig}"
	_state_file="${GIT_SETUP_STATE_FILE:-${HOME}/.ssh/.git-ssh-identities.json}"
	_ssh_dir="${GIT_SETUP_SSH_DIR:-${HOME}/.ssh}"
	_dry_run="${GIT_SETUP_DRY_RUN:-false}"

	_gs_print_header "Import Identity Configuration"

	if [ -z "${_import_file}" ]; then
		_gs_prompt "_import_file" "Path to export file"
	fi

	if [ ! -f "${_import_file}" ]; then
		_gs_print_error "File not found: ${_import_file}"
		return 1
	fi

	_gs_print_warn "This will overwrite your current SSH and Git configurations!"
	if ! _gs_prompt_yn "Continue?"; then
		_gs_print_info "Cancelled"
		return 0
	fi

	# Backup current configs
	_gs_create_backup "${_ssh_config}" "ssh_config"
	_gs_create_backup "${_git_config}" "gitconfig"

	_temp_dir=$(mktemp -d) || {
		_gs_print_error "Failed to create temp directory"
		return 1
	}
	# Track temp dir for cleanup
	_GS_TEMP_FILES="${_GS_TEMP_FILES-}:${_temp_dir}"

	if [ "${_dry_run}" = "true" ]; then
		_gs_print_dry "Would extract and restore from: ${_import_file}"
	else
		if ! tar -xzf "${_import_file}" -C "${_temp_dir}"; then
			_gs_print_error "Failed to extract archive"
			[ -n "${_temp_dir}" ] && [ -d "${_temp_dir}" ] && rm -rf "${_temp_dir}"
			return 1
		fi

		# Restore SSH config
		[ -f "${_temp_dir}/ssh/config" ] && cp "${_temp_dir}/ssh/config" "${_ssh_config}"

		# Restore state file
		[ -f "${_temp_dir}/ssh/identities.state" ] && cp "${_temp_dir}/ssh/identities.state" "${_state_file}"

		# Restore allowed signers
		[ -f "${_temp_dir}/ssh/allowed_signers" ] && cp "${_temp_dir}/ssh/allowed_signers" "${_ssh_dir}/"

		# Restore git configs
		for _cfg in "${_temp_dir}/git/"*; do
			[ -f "${_cfg}" ] && cp "${_cfg}" "${HOME}/"
		done

		[ -f "${_temp_dir}/git/gitconfig" ] && cp "${_temp_dir}/git/gitconfig" "${_git_config}"

		_gs_print_success "Configuration imported!"
		_gs_print_warn "You'll need to ensure SSH keys are in place manually"
	fi

	# Cleanup (safety check)
	[ -n "${_temp_dir}" ] && [ -d "${_temp_dir}" ] && rm -rf "${_temp_dir}"
}
