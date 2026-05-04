#!/bin/sh
# Install git if not present
# Dependencies: is_git_installed, core/print_info, core/print_error, core/detect_os, get_git_package, install_package

# Usage: _gs_install_git
_gs_install_git() {
	if _gs_is_git_installed; then
		_git_version=$(git --version 2>/dev/null | head -1)
		_gs_print_info "Git already installed: ${_git_version}"
		return 0
	fi

	_os_type=$(_gs_detect_os)
	_package=$(_gs_get_git_package "${_os_type}")

	if [ -z "${_package}" ]; then
		_gs_print_error "No git package defined for ${_os_type}"
		return 1
	fi

	_gs_install_package "${_package}"
}
