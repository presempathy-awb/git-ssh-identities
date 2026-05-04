#!/bin/sh
# lib/file/ensure_directories.sh - Ensure required directories exist (POSIX-compliant)
# Sourced by git-setup.sh - requires GIT_SETUP_SSH_DIR, GIT_SETUP_BACKUP_DIR, LOG_DIR

# Source guard - only load once
case "${_GS_SOURCED_LIBS-}" in
*:ensure_directories:*) return 0 2>/dev/null || exit 0 ;;
esac
_GS_SOURCED_LIBS="${_GS_SOURCED_LIBS-}:ensure_directories:"

# Ensure directories exist (with error handling)
# Usage: _gs_ensure_directories
# Returns: 0 on success, exits on failure
_gs_ensure_directories() {
	if [ ! -d "${GIT_SETUP_SSH_DIR}" ]; then
		if ! mkdir -p "${GIT_SETUP_SSH_DIR}"; then
			echo "[ERROR] Failed to create SSH directory: ${GIT_SETUP_SSH_DIR}" >&2
			exit 1
		fi
		chmod 700 "${GIT_SETUP_SSH_DIR}"
	fi
	if [ ! -d "${GIT_SETUP_BACKUP_DIR}" ]; then
		if ! mkdir -p "${GIT_SETUP_BACKUP_DIR}"; then
			echo "[ERROR] Failed to create backup directory: ${GIT_SETUP_BACKUP_DIR}" >&2
			exit 1
		fi
	fi
	if [ ! -d "${LOG_DIR}" ]; then
		if ! mkdir -p "${LOG_DIR}"; then
			echo "[ERROR] Failed to create log directory: ${LOG_DIR}" >&2
			exit 1
		fi
	fi
}
