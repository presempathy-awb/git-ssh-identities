#!/bin/sh
# Check and install all required dependencies
# Dependencies: core/print_header, core/print_info, core/print_success, core/print_warn, core/print_error, core/print_dry, core/detect_os, core/get_package_manager, core/prompt_yn, is_git_installed, is_ssh_installed, is_curl_installed, install_homebrew, get_update_cmd, install_git, install_ssh_client, install_curl

# Usage: _gs_install_dependencies
_gs_install_dependencies() {
	_dry_run="${GIT_SETUP_DRY_RUN:-false}"
	_use_color="${GIT_SETUP_USE_COLOR:-true}"

	_gs_print_header "Checking Dependencies"

	_os_type=$(_gs_detect_os)
	_pkg_mgr=$(_gs_get_package_manager)

	_gs_print_info "Detected OS: ${_os_type}"
	_gs_print_info "Package manager: ${_pkg_mgr:-none detected}"
	printf '\n'

	# Check current status
	printf 'Checking required tools...\n'

	# Track missing as colon-separated
	_missing=""

	if _gs_is_git_installed; then
		_git_ver=$(git --version 2>/dev/null | sed 's/git version //')
		if [ "${_use_color}" = "true" ]; then
			printf '  \033[32m✓\033[0m git (%s)\n' "${_git_ver}"
		else
			printf '  ✓ git (%s)\n' "${_git_ver}"
		fi
	else
		if [ "${_use_color}" = "true" ]; then
			printf '  \033[31m✗\033[0m git (not installed)\n'
		else
			printf '  ✗ git (not installed)\n'
		fi
		_missing="${_missing}git:"
	fi

	if _gs_is_ssh_installed; then
		_ssh_ver=$(ssh -V 2>&1 | sed 's/,.*//')
		if [ "${_use_color}" = "true" ]; then
			printf '  \033[32m✓\033[0m ssh (%s)\n' "${_ssh_ver}"
		else
			printf '  ✓ ssh (%s)\n' "${_ssh_ver}"
		fi
	else
		if [ "${_use_color}" = "true" ]; then
			printf '  \033[31m✗\033[0m ssh (not installed)\n'
		else
			printf '  ✗ ssh (not installed)\n'
		fi
		_missing="${_missing}ssh:"
	fi

	if _gs_is_curl_installed; then
		_curl_ver=$(curl --version 2>/dev/null | head -1 | awk '{print $2}')
		if [ "${_use_color}" = "true" ]; then
			printf '  \033[32m✓\033[0m curl (%s)\n' "${_curl_ver}"
		else
			printf '  ✓ curl (%s)\n' "${_curl_ver}"
		fi
	else
		if [ "${_use_color}" = "true" ]; then
			printf '  \033[31m✗\033[0m curl (not installed)\n'
		else
			printf '  ✗ curl (not installed)\n'
		fi
		_missing="${_missing}curl:"
	fi

	printf '\n'

	# Remove trailing colon from missing
	_missing="${_missing%:}"

	if [ -z "${_missing}" ]; then
		_gs_print_success "All required dependencies are installed!"
		return 0
	fi

	# Format missing list for display (replace colons with spaces)
	_missing_display=$(echo "${_missing}" | tr ':' ' ')

	_gs_print_warn "Missing dependencies: ${_missing_display}"
	printf '\n'

	# Check for package manager
	if [ -z "${_pkg_mgr}" ]; then
		if [ "${_os_type}" = "macos" ]; then
			_gs_print_warn "No package manager found. Homebrew is recommended for macOS."
			_gs_install_homebrew || true
			_pkg_mgr=$(_gs_get_package_manager)
		fi

		if [ -z "${_pkg_mgr}" ]; then
			_gs_print_error "No supported package manager found"
			_gs_print_info "Please install the following manually: ${_missing_display}"
			return 1
		fi
	fi

	# Ask to install
	if ! _gs_prompt_yn "Install missing dependencies?" "y"; then
		_gs_print_info "Skipping dependency installation"
		_gs_print_warn "Some features may not work without: ${_missing_display}"
		return 1
	fi

	# Update package manager first
	_update_cmd=$(_gs_get_update_cmd "${_pkg_mgr}")
	if [ -n "${_update_cmd}" ]; then
		_gs_print_info "Updating package lists..."
		if [ "${_dry_run}" = "true" ]; then
			_gs_print_dry "Would run: ${_update_cmd}"
		else
			eval "${_update_cmd}" >/dev/null 2>&1 || _gs_print_warn "Package update failed (continuing anyway)"
		fi
	fi

	# Install missing packages
	_install_failed=false

	# Iterate over colon-separated missing deps
	_old_ifs="${IFS}"
	IFS=':'
	for _dep in ${_missing}; do
		[ -z "${_dep}" ] && continue
		case "${_dep}" in
		git)
			_gs_install_git || _install_failed=true
			;;
		ssh)
			_gs_install_ssh_client || _install_failed=true
			;;
		curl)
			_gs_install_curl || _install_failed=true
			;;
		esac
	done
	IFS="${_old_ifs}"

	printf '\n'

	if [ "${_install_failed}" = "true" ]; then
		_gs_print_warn "Some dependencies could not be installed"
		return 1
	fi

	_gs_print_success "All dependencies installed successfully!"
	return 0
}
