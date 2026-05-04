#!/bin/sh
# lib/platform/detect_os.sh - Detect current operating system (POSIX-compliant)
# Sourced by git-setup.sh

# Get the current OS type
# Returns: "macos", "windows", "debian", "ubuntu", "fedora", "rhel", "arch", "alpine", "freebsd", "unknown"
_gs_detect_os() {
	_os_type="unknown"
	_uname_s=""
	_uname_s=$(uname -s 2>/dev/null) || true

	if [ "${_uname_s}" = "Darwin" ]; then
		_os_type="macos"
	elif case "${_uname_s}" in MINGW* | MSYS* | CYGWIN*) true ;; *) false ;; esac; then
		_os_type="windows"
	elif [ -f /etc/os-release ]; then
		# Source os-release to get ID
		_os_id=""
		while IFS='=' read -r _key _value; do
			case "${_key}" in
			ID) _os_id=$(echo "${_value}" | tr -d '"') ;;
			esac
		done </etc/os-release

		case "${_os_id}" in
		debian) _os_type="debian" ;;
		ubuntu) _os_type="ubuntu" ;;
		fedora) _os_type="fedora" ;;
		rhel | centos | rocky | almalinux) _os_type="rhel" ;;
		arch | manjaro | endeavouros) _os_type="arch" ;;
		alpine) _os_type="alpine" ;;
		opensuse* | suse*) _os_type="suse" ;;
		*) _os_type="${_os_id:-unknown}" ;;
		esac
	elif [ "$(uname)" = "FreeBSD" ]; then
		_os_type="freebsd"
	fi

	echo "${_os_type}"
}
