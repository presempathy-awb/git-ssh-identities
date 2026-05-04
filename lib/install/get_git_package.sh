#!/bin/sh
# Get git package name for OS
# No dependencies

# Usage: pkg=$(_gs_get_git_package "debian")
_gs_get_git_package() {
	_os_type="$1"
	case "${_os_type}" in
	macos | debian | ubuntu | fedora | rhel | arch | alpine | suse | freebsd)
		echo "git"
		;;
	windows)
		echo "Git.Git"
		;;
	*)
		echo "git"
		;;
	esac
}
