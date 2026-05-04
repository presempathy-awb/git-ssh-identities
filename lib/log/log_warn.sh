#!/bin/sh
# lib/log/log_warn.sh - Warning level logging (POSIX-compliant)
# Sourced by git-setup.sh - requires log.sh

# Log warning level message
# Usage: _gs_log_warn "message"
_gs_log_warn() { _gs_log "WARN" "$@"; }
