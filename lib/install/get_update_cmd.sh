#!/bin/sh
# Get update command for a package manager
# No dependencies

# Usage: cmd=$(_gs_get_update_cmd "apt")
_gs_get_update_cmd() {
	_pkg_mgr="$1"
	_use_sudo=""

	if [ "$(id -u)" -ne 0 ] 2>/dev/null && [ "${_pkg_mgr}" != "brew" ] && [ "${_pkg_mgr}" != "winget" ] && [ "${_pkg_mgr}" != "choco" ]; then
		_use_sudo="sudo "
	fi

	case "${_pkg_mgr}" in
	apt)
		echo "${_use_sudo}apt-get update"
		;;
	dnf | yum)
		echo "${_use_sudo}${_pkg_mgr} check-update || true"
		;;
	pacman)
		echo "${_use_sudo}pacman -Sy"
		;;
	apk)
		echo "${_use_sudo}apk update"
		;;
	zypper)
		echo "${_use_sudo}zypper refresh"
		;;
	pkg)
		echo "${_use_sudo}pkg update"
		;;
	brew)
		echo "brew update"
		;;
	winget)
		echo "winget upgrade --all --accept-source-agreements --accept-package-agreements"
		;;
	choco)
		echo "choco upgrade all -y"
		;;
	*)
		echo ""
		;;
	esac
}
