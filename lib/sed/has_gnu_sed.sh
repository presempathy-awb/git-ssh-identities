#!/bin/sh
# lib/sed/has_gnu_sed.sh - Detect GNU sed availability (POSIX-compliant)
# Sourced by git-setup.sh

# Detect if GNU coreutils sed is available
# Usage: if _gs_has_gnu_sed; then ...
# Returns: 0 if GNU sed is available, 1 otherwise
_gs_has_gnu_sed() {
	sed --version >/dev/null 2>&1
}
