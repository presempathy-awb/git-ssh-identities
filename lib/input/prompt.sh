#!/bin/sh
# lib/input/prompt.sh - Prompt for input and set a global variable (POSIX-compliant)
# Sourced by git-setup.sh

# Prompt for input and set a global variable
# Note: POSIX sh doesn't have indirect variable assignment, so this uses eval
# Prompts go to stderr so command substitution only captures intended output.
# Usage: _gs_prompt "varname" "Prompt text" "default"
# Sets: The variable named by $1 to the user's response
_gs_prompt() {
	_var_name="$1"
	_prompt_text="$2"
	_default_val="${3-}"

	# Non-interactive: use default or empty (avoids read EOF → exit under set -e)
	if [ ! -t 0 ]; then
		_response="${_default_val}"
	else
		if [ -n "${_default_val}" ]; then
			printf "%s [%s]: " "${_prompt_text}" "${_default_val}" >&2
			read -r _response || true
			if [ -z "${_response}" ]; then
				_response="${_default_val}"
			fi
		else
			printf "%s: " "${_prompt_text}" >&2
			read -r _response || true
		fi
	fi

	# Use eval for indirect assignment (safely escaped)
	eval "${_var_name}=\"\$_response\""
}
