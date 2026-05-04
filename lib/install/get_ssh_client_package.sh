#!/bin/sh
# Get SSH client package name for OS
# No dependencies

# Usage: pkg=$(_gs_get_ssh_client_package "debian")
_gs_get_ssh_client_package() {
	_os_type="$1"
	case "${_os_type}" in
	macos)
		echo "" # Built-in
		;;
	debian | ubuntu)
		echo "openssh-client"
		;;
	fedora | rhel | suse)
		echo "openssh-clients"
		;;
	arch)
		echo "openssh"
		;;
	alpine)
		echo "openssh-client"
		;;
	freebsd)
		echo "openssh-portable"
		;;
	windows)
		echo "OpenSSH.OpenSSH"
		;;
	*)
		echo "openssh-client"
		;;
	esac
}
