#!/bin/sh
# Get curl package name for OS
# No dependencies

# Usage: pkg=$(_gs_get_curl_package "debian")
_gs_get_curl_package() {
	_os_type="$1"
	case "${_os_type}" in
	macos | windows)
		echo "" # Built-in
		;;
	debian | ubuntu | fedora | rhel | arch | alpine | suse | freebsd)
		echo "curl"
		;;
	*)
		echo "curl"
		;;
	esac
}
