#!/bin/sh
# lib/log/log_error.sh - Error level logging (POSIX-compliant)
# Sourced by git-setup.sh - requires log.sh

# Log error level message
# Usage: _gs_log_error "message"
_gs_log_error() { _gs_log "ERROR" "$@"; }
