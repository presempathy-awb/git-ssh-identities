#!/bin/sh
# lib/input/prompt_yn.sh - Yes/No prompt (POSIX-compliant)
# Sourced by git-setup.sh

# Yes/No prompt
# Usage: if _gs_prompt_yn "Continue?" "y"; then ...
# Args: prompt_text, default (y or n)
# Returns: 0 for yes, 1 for no
_gs_prompt_yn() {
	_prompt_text="$1"
	_default="${2:-n}"

	# Non-interactive: use default (avoids read EOF → exit under set -e)
	if [ ! -t 0 ]; then
		[ "${_default}" = "y" ] && return 0
		return 1
	fi

	if [ "${_default}" = "y" ]; then
		printf "%s [Y/n]: " "${_prompt_text}" >&2
		read -r _response || true
		case "${_response}" in
		"" | [Yy]*) return 0 ;;
		*) return 1 ;;
		esac
	else
		printf "%s [y/N]: " "${_prompt_text}" >&2
		read -r _response || true
		case "${_response}" in
		[Yy]*) return 0 ;;
		*) return 1 ;;
		esac
	fi
}
