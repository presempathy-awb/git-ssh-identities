#!/bin/sh
# Install SSH client if not present
# Dependencies: is_ssh_installed, core/print_info, core/print_error, core/detect_os, get_ssh_client_package, install_package

# Usage: _gs_install_ssh_client
_gs_install_ssh_client() {
	if _gs_is_ssh_installed; then
		_ssh_version=$(ssh -V 2>&1 | head -1)
		_gs_print_info "SSH client already installed: ${_ssh_version}"
		return 0
	fi

	_os_type=$(_gs_detect_os)
	_package=$(_gs_get_ssh_client_package "${_os_type}")

	if [ -z "${_package}" ]; then
		if [ "${_os_type}" = "macos" ]; then
			_gs_print_info "SSH client is built into macOS"
			return 0
		fi
		_gs_print_error "No SSH client package defined for ${_os_type}"
		return 1
	fi

	_gs_install_package "${_package}"
}
