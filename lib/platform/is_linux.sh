#!/bin/sh
# lib/platform/is_linux.sh - Detect Linux platform (POSIX-compliant)
# Sourced by git-setup.sh

# Detect if we're on Linux
# Usage: if _gs_is_linux; then ...
# Returns: 0 if Linux, 1 otherwise
_gs_is_linux() {
	[ "$(uname)" = "Linux" ]
}
