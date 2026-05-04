#!/bin/sh
# lib/modes/export_config.sh - Export identity configuration for backup (POSIX sh)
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
#   _gs_get_all_contexts

# Source guard - only load once
case "${_GS_SOURCED_LIBS-}" in
*:export_config:*) return 0 2>/dev/null || exit 0 ;;
esac
_GS_SOURCED_LIBS="${_GS_SOURCED_LIBS-}:export_config:"

# Export identity configuration for backup
# Usage: _gs_export_config [output_file]
_gs_export_config() {
	_export_file="${1:-${HOME}/git-identities-export.tar.gz}"
	_ssh_config="${GIT_SETUP_SSH_CONFIG:-${HOME}/.ssh/config}"
	_git_config="${GIT_SETUP_GIT_CONFIG:-${HOME}/.gitconfig}"
	_state_file="${GIT_SETUP_STATE_FILE:-${HOME}/.ssh/.git-ssh-identities.json}"
	_dry_run="${GIT_SETUP_DRY_RUN:-false}"

	_gs_print_header "Export Identity Configuration"

	_temp_dir=$(mktemp -d) || {
		_gs_print_error "Failed to create temp directory"
		return 1
	}
	# Track temp dir for cleanup
	_GS_TEMP_FILES="${_GS_TEMP_FILES-}:${_temp_dir}"

	_gs_print_info "Collecting configuration files..."

	# Copy relevant files
	mkdir -p "${_temp_dir}/ssh"
	mkdir -p "${_temp_dir}/git"

	# SSH config (strip keys themselves for security)
	if [ -f "${_ssh_config}" ]; then
		cp "${_ssh_config}" "${_temp_dir}/ssh/config"
	fi

	# State file
	if [ -f "${_state_file}" ]; then
		cp "${_state_file}" "${_temp_dir}/ssh/identities.state"
	fi

	# Git configs
	_all_contexts=$(_gs_get_all_contexts)
	_old_ifs="${IFS}"
	IFS=':'
	for _ctx in ${_all_contexts}; do
		[ -z "${_ctx}" ] && continue
		_cfg="${HOME}/.gitconfig-${_ctx}"
		[ -f "${_cfg}" ] && cp "${_cfg}" "${_temp_dir}/git/"
	done
	IFS="${_old_ifs}"

	# Global gitconfig
	[ -f "${_git_config}" ] && cp "${_git_config}" "${_temp_dir}/git/gitconfig"

	# Allowed signers
	_ssh_dir="${GIT_SETUP_SSH_DIR:-${HOME}/.ssh}"
	[ -f "${_ssh_dir}/allowed_signers" ] && cp "${_ssh_dir}/allowed_signers" "${_temp_dir}/ssh/"

	# Create archive
	if [ "${_dry_run}" = "true" ]; then
		_gs_print_dry "Would create archive: ${_export_file}"
	else
		if ! tar -czf "${_export_file}" -C "${_temp_dir}" .; then
			_gs_print_error "Failed to create archive"
			[ -n "${_temp_dir}" ] && [ -d "${_temp_dir}" ] && rm -rf "${_temp_dir}"
			return 1
		fi
		_gs_print_success "Exported to: ${_export_file}"
		_gs_print_warn "Note: SSH keys are NOT included for security. Back them up separately!"
	fi

	# Cleanup (safety check)
	[ -n "${_temp_dir}" ] && [ -d "${_temp_dir}" ] && rm -rf "${_temp_dir}"
}
