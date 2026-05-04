#!/bin/sh
# Install a single package
# Dependencies: core/print_error, core/print_info, core/print_dry, core/print_success, core/log_info, core/log_error, core/get_package_manager, get_install_cmd

# Usage: _gs_install_package "git"
_gs_install_package() {
	_package="$1"
	_dry_run="${GIT_SETUP_DRY_RUN:-false}"
	_pkg_mgr=$(_gs_get_package_manager)

	if [ -z "${_pkg_mgr}" ]; then
		_gs_print_error "No supported package manager found"
		_gs_print_info "Please install ${_package} manually"
		return 1
	fi

	_install_cmd=$(_gs_get_install_cmd "${_pkg_mgr}" "${_package}")

	if [ -z "${_install_cmd}" ]; then
		_gs_print_error "Cannot determine install command for ${_package}"
		return 1
	fi

	if [ "${_dry_run}" = "true" ]; then
		_gs_print_dry "Would run: ${_install_cmd}"
		return 0
	fi

	_gs_print_info "Installing ${_package}..."
	_gs_log_info "Running: ${_install_cmd}"

	if ! eval "${_install_cmd}"; then
		_gs_print_error "Failed to install ${_package}"
		_gs_log_error "Installation failed: ${_package}"
		return 1
	fi

	_gs_print_success "Installed ${_package}"
	_gs_log_info "Installed ${_package}"
	return 0
}
