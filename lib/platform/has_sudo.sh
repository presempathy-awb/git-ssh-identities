#!/bin/sh
# lib/platform/has_sudo.sh - Check if running with sudo/root privileges (POSIX-compliant)
# Sourced by git-setup.sh

# Check if running with sudo/root privileges
# Usage: if _gs_has_sudo; then ...
_gs_has_sudo() {
	if [ "$(id -u)" -eq 0 ]; then
		return 0
	elif command -v sudo >/dev/null 2>&1 && sudo -n true 2>/dev/null; then
		return 0
	fi
	return 1
}
