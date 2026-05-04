#!/bin/sh
# lib/file/timeout.sh - Run command with timeout (POSIX-compliant)
# Sourced by git-setup.sh

# Run command with timeout (works on Linux and macOS with coreutils)
# Usage: _gs_timeout 5 some_command arg1 arg2
# Returns: command exit code, or 124 if timed out
_gs_timeout() {
	_seconds="$1"
	shift

	if command -v timeout >/dev/null 2>&1; then
		timeout "${_seconds}" "$@"
	elif command -v gtimeout >/dev/null 2>&1; then
		gtimeout "${_seconds}" "$@"
	else
		# Fallback: no timeout, just run directly
		"$@"
	fi
}
