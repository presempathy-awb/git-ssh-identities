#!/bin/sh
# lib/ui/get_clipboard_cmd.sh - Get clipboard copy command for current platform (POSIX-compliant)
# Sourced by git-setup.sh

# Get the clipboard copy command for current platform
# Usage: clip_cmd=$(_gs_get_clipboard_cmd)
# Returns: command string, or empty if no clipboard available
_gs_get_clipboard_cmd() {
	if command -v wl-copy >/dev/null 2>&1 && [ -n "${WAYLAND_DISPLAY-}" ]; then
		echo "wl-copy"
	elif command -v xclip >/dev/null 2>&1; then
		echo "xclip -selection clipboard"
	elif command -v xsel >/dev/null 2>&1; then
		echo "xsel --clipboard --input"
	elif command -v pbcopy >/dev/null 2>&1; then
		echo "pbcopy"
	fi
}
