#!/bin/sh
# lib/input/prompt_choice.sh - Multiple choice prompt (POSIX-compliant)
# Sourced by git-setup.sh - requires GIT_SETUP_USE_COLOR, colors.sh
# Required functions: _gs_prompt

# Multiple choice prompt
# Usage: choice=$(_gs_prompt_choice "Select option" "option1" "option2" "option3")
# Returns: The selected option number (1-indexed)
_gs_prompt_choice() {
	_prompt_text="$1"
	shift

	printf "\n"
	_i=1
	for _opt in "$@"; do
		if [ "${GIT_SETUP_USE_COLOR:-true}" = "true" ]; then
			printf "  ${_COLOR_YELLOW}%d)${_COLOR_RESET} %s\n" "${_i}" "${_opt}"
		else
			printf "  %d) %s\n" "${_i}" "${_opt}"
		fi
		_i=$((_i + 1))
	done
	printf "\n"

	_gs_prompt "choice" "${_prompt_text}" "1"

	# Validate choice is numeric
	case "${choice}" in
	'' | *[!0-9]*)
		echo "1"
		return
		;;
	esac

	# Calculate number of options
	_num_opts=$#

	if [ "${choice}" -ge 1 ] && [ "${choice}" -le "${_num_opts}" ]; then
		echo "${choice}"
	else
		echo "1"
	fi
}
