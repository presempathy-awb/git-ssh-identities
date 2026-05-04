#!/bin/sh
# lib/install/check_required_commands.sh - Check for required commands (POSIX-compliant)

# Source guard - only load once
case "${_GS_SOURCED_LIBS-}" in
*:check_required_commands:*) return 0 2>/dev/null || exit 0 ;;
esac
_GS_SOURCED_LIBS="${_GS_SOURCED_LIBS-}:check_required_commands:"

# Validate required commands are available
# Usage: _gs_check_required_commands
# Returns: 0 if all present, exits with error if any missing
_gs_check_required_commands() {
	_missing=""
	for cmd in git ssh-keygen curl; do
		if ! command -v "${cmd}" >/dev/null 2>&1; then
			_missing="${_missing} ${cmd}"
		fi
	done
	if [ -n "${_missing}" ]; then
		echo "[ERROR] Required commands not found:${_missing}" >&2
		echo "" >&2
		echo "Options to fix:" >&2
		echo "  1. Run: ./git-setup.sh --install" >&2
		echo "  2. Install manually: your-package-manager install${_missing}" >&2
		exit 1
	fi
}
