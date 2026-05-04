#!/bin/sh
# lib/ui/copy_to_clipboard.sh - Copy text to clipboard (POSIX-compliant)
# Sourced by git-setup.sh - requires get_clipboard_cmd.sh

# Copy text to clipboard
# Usage: echo "text" | _gs_copy_to_clipboard
#    or: _gs_copy_to_clipboard < file.txt
# Returns: 0 on success, 1 if no clipboard available
_gs_copy_to_clipboard() {
	_clip_cmd=$(_gs_get_clipboard_cmd)

	if [ -n "${_clip_cmd}" ]; then
		# Use eval to handle commands with spaces/args
		eval "${_clip_cmd}"
		return $?
	fi
	return 1
}
