#!/bin/sh
# Install curl if not present
# Dependencies: is_curl_installed, core/print_info, core/print_error, core/detect_os, get_curl_package, install_package

# Usage: _gs_install_curl
_gs_install_curl() {
	if _gs_is_curl_installed; then
		_curl_version=$(curl --version 2>/dev/null | head -1)
		_gs_print_info "curl already installed: ${_curl_version}"
		return 0
	fi

	_os_type=$(_gs_detect_os)
	_package=$(_gs_get_curl_package "${_os_type}")

	if [ -z "${_package}" ]; then
		if [ "${_os_type}" = "macos" ]; then
			_gs_print_info "curl is built into macOS"
			return 0
		fi
		_gs_print_error "No curl package defined for ${_os_type}"
		return 1
	fi

	_gs_install_package "${_package}"
}
