#!/bin/sh
# Get SSH server package name for OS (optional)
# No dependencies

# Usage: pkg=$(_gs_get_ssh_server_package "debian")
_gs_get_ssh_server_package() {
	_os_type="$1"
	case "${_os_type}" in
	macos)
		echo "" # Built-in (Remote Login)
		;;
	debian | ubuntu | fedora | rhel | suse)
		echo "openssh-server"
		;;
	arch)
		echo "openssh"
		;;
	alpine)
		echo "openssh-server"
		;;
	freebsd)
		echo "openssh-portable"
		;;
	windows)
		echo "OpenSSH.OpenSSH"
		;;
	*)
		echo "openssh-server"
		;;
	esac
}
