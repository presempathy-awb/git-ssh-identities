#!/bin/sh
# lib/platform/is_bsd.sh - Detect BSD platform (POSIX-compliant)
# Sourced by git-setup.sh

# Detect if we're on BSD (FreeBSD, NetBSD, OpenBSD)
# Usage: if _gs_is_bsd; then ...
# Returns: 0 if BSD, 1 otherwise
_gs_is_bsd() {
	case "$(uname)" in
	*BSD) return 0 ;;
	*) return 1 ;;
	esac
}
