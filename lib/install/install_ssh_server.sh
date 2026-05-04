#!/bin/sh
# Install SSH server (optional)
# Dependencies: core/print_info, core/print_error, core/detect_os, get_ssh_server_package, install_package

# Usage: _gs_install_ssh_server
_gs_install_ssh_server() {
	_os_type=$(_gs_detect_os)
	_package=$(_gs_get_ssh_server_package "${_os_type}")

	if [ -z "${_package}" ]; then
		if [ "${_os_type}" = "macos" ]; then
			_gs_print_info "SSH server on macOS: Enable 'Remote Login' in System Settings > General > Sharing"
			return 0
		fi
		_gs_print_error "No SSH server package defined for ${_os_type}"
		return 1
	fi

	_gs_install_package "${_package}"
}
