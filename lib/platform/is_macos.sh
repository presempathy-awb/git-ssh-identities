#!/bin/sh
# lib/platform/is_macos.sh - Detect macOS platform (POSIX-compliant)
# Sourced by git-setup.sh

# Detect if we're on macOS
# Usage: if _gs_is_macos; then ...
# Returns: 0 if macOS, 1 otherwise
_gs_is_macos() {
	[ "$(uname)" = "Darwin" ]
}
