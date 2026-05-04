#!/bin/sh
# Get install command for a package manager
# No dependencies

# Usage: cmd=$(_gs_get_install_cmd "apt" "git")
_gs_get_install_cmd() {
	_pkg_mgr="$1"
	_package="$2"
	_use_sudo=""

	# Determine if we need sudo (not for brew, winget, or choco)
	if [ "$(id -u)" -ne 0 ] 2>/dev/null && [ "${_pkg_mgr}" != "brew" ] && [ "${_pkg_mgr}" != "winget" ] && [ "${_pkg_mgr}" != "choco" ]; then
		_use_sudo="sudo "
	fi

	case "${_pkg_mgr}" in
	apt)
		echo "${_use_sudo}apt-get install -y ${_package}"
		;;
	dnf)
		echo "${_use_sudo}dnf install -y ${_package}"
		;;
	yum)
		echo "${_use_sudo}yum install -y ${_package}"
		;;
	pacman)
		echo "${_use_sudo}pacman -S --noconfirm ${_package}"
		;;
	apk)
		echo "${_use_sudo}apk add ${_package}"
		;;
	zypper)
		echo "${_use_sudo}zypper install -y ${_package}"
		;;
	pkg)
		echo "${_use_sudo}pkg install -y ${_package}"
		;;
	brew)
		echo "brew install ${_package}"
		;;
	winget)
		echo "winget install --id ${_package} --exact --accept-source-agreements --accept-package-agreements"
		;;
	choco)
		echo "choco install ${_package} -y"
		;;
	*)
		echo ""
		;;
	esac
}
