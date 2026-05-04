#!/bin/sh
# lib/file/has_gnu_stat.sh - Detect GNU stat availability (POSIX-compliant)
# Sourced by git-setup.sh

# Detect if GNU coreutils stat is available
# Usage: if _gs_has_gnu_stat; then ...
# Returns: 0 if GNU stat is available, 1 otherwise
_gs_has_gnu_stat() {
	stat --version >/dev/null 2>&1
}
