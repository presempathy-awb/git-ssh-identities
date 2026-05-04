#!/bin/sh
# lib/platform/get_package_manager.sh - Get package manager for current OS (POSIX-compliant)
# Sourced by git-setup.sh - requires detect_os.sh

# Get package manager for current OS
# Returns: package manager command (apt, dnf, brew, etc.)
_gs_get_package_manager() {
	_os_type=$(_gs_detect_os)

	case "${_os_type}" in
	macos)
		if command -v brew >/dev/null 2>&1; then
			echo "brew"
		else
			echo ""
		fi
		;;
	debian | ubuntu)
		echo "apt"
		;;
	fedora)
		echo "dnf"
		;;
	rhel)
		if command -v dnf >/dev/null 2>&1; then
			echo "dnf"
		else
			echo "yum"
		fi
		;;
	arch)
		echo "pacman"
		;;
	alpine)
		echo "apk"
		;;
	suse)
		echo "zypper"
		;;
	freebsd)
		echo "pkg"
		;;
	windows)
		if command -v winget >/dev/null 2>&1; then
			echo "winget"
		elif command -v choco >/dev/null 2>&1; then
			echo "choco"
		else
			echo ""
		fi
		;;
	*)
		echo ""
		;;
	esac
}
