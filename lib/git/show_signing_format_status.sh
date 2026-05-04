#!/bin/sh
# lib/git/show_signing_format_status.sh
# Ensure global gpg.format is ssh (if unset) and print one "Git signing format" line.
# Single place for diagnostics and any other caller that needs to show signing format.
#
# Required functions:
#   _gs_ensure_global_gpg_format_ssh, _gs_print_success, _gs_print_info, _gs_print_warn

# Source guard - only load once
case "${_GS_SOURCED_LIBS-}" in
*:show_signing_format_status:*) return 0 2>/dev/null || exit 0 ;;
esac
_GS_SOURCED_LIBS="${_GS_SOURCED_LIBS-}:show_signing_format_status:"

# Ensure global gpg.format is ssh then print one status line (success / info / warn).
# Usage: _gs_show_signing_format_status
_gs_show_signing_format_status() {
	_gs_ensure_global_gpg_format_ssh
	_gpg_format=$(git config --global gpg.format 2>/dev/null) || true
	# Trim leading/trailing whitespace (git config can return with newline)
	_gpg_format=$(echo "${_gpg_format}" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')
	if [ -z "${_gpg_format}" ]; then
		_gs_print_warn "  Could not set global gpg.format (run: git config --global gpg.format ssh)"
		return 0
	fi
	if [ "${_gpg_format}" = "ssh" ]; then
		_gs_print_success "  Git signing format: SSH"
	else
		_gs_print_info "  Git signing format: ${_gpg_format:-not set}"
	fi
}
