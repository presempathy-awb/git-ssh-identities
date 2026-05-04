#!/bin/sh
# lib/log/log_info.sh - Info level logging (POSIX-compliant)
# Sourced by git-setup.sh - requires log.sh

# Log info level message
# Usage: _gs_log_info "message"
_gs_log_info() { _gs_log "INFO" "$@"; }
