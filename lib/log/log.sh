#!/bin/sh
# lib/log/log.sh - Core logging function (POSIX-compliant)
# Sourced by git-setup.sh - requires GIT_SETUP_LOG_FILE

# Core logging function
# Usage: _gs_log "LEVEL" "message"
_gs_log() {
	_level="$1"
	shift
	_message="$*"
	_timestamp=$(date '+%Y-%m-%d %H:%M:%S')
	# Silently fail if log file isn't writable (don't interrupt script)
	echo "[$_timestamp] [$_level] $_message" >>"${GIT_SETUP_LOG_FILE:-/dev/null}" 2>/dev/null || true
}
