#!/bin/sh
# lib/git/ensure_global_gpg_format_ssh.sh
# Ensure global gpg.format is set to ssh (for SSH commit signing).
# Used by status dashboard and diagnostics so both code paths stay in sync.
#
# Required functions: none

# Source guard - only load once
case "${_GS_SOURCED_LIBS-}" in
*:ensure_global_gpg_format_ssh:*) return 0 2>/dev/null || exit 0 ;;
esac
_GS_SOURCED_LIBS="${_GS_SOURCED_LIBS-}:ensure_global_gpg_format_ssh:"

# Ensure global gpg.format is ssh (set if unset). No output.
# Usage: _gs_ensure_global_gpg_format_ssh
_gs_ensure_global_gpg_format_ssh() {
	_gpg_fmt=$(git config --global gpg.format 2>/dev/null) || true
	if [ -z "${_gpg_fmt}" ]; then
		git config --global gpg.format ssh 2>/dev/null || true
	fi
}
