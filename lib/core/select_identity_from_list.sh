#!/bin/sh
# lib/core/select_identity_from_list.sh - Display identity list and get user selection (POSIX-compliant)
# Sourced by git-setup.sh - requires GIT_SETUP_USE_COLOR, colors.sh
# Required functions: _gs_get_all_contexts, _gs_print_warn, _gs_prompt, _gs_print_error

# Display identity list and get user selection
# Usage: context=$(_gs_select_identity_from_list "Select identity:")
# Returns: selected context name, or empty if cancelled/invalid
_gs_select_identity_from_list() {
	_prompt_text="${1:-Select identity:}"
	_use_color="${GIT_SETUP_USE_COLOR:-true}"

	# Get contexts as newline-separated list
	_contexts=$(_gs_get_all_contexts)

	if [ -z "${_contexts}" ]; then
		_gs_print_warn "No identities configured"
		return 1
	fi

	printf "%s\n" "${_prompt_text}"
	_i=1
	echo "${_contexts}" | while IFS= read -r _ctx; do
		[ -z "${_ctx}" ] && continue
		if [ "${_use_color}" = "true" ]; then
			printf "  ${_COLOR_YELLOW}%d)${_COLOR_RESET} %s\n" "${_i}" "${_ctx}"
		else
			printf "  %d) %s\n" "${_i}" "${_ctx}"
		fi
		_i=$((_i + 1))
	done
	printf "\n"

	_gs_prompt "choice" "Enter number" "1"

	# Validate choice is numeric
	case "${choice}" in
	'' | *[!0-9]*)
		_gs_print_error "Invalid selection"
		return 1
		;;
	esac

	# Count contexts (grep -c exits 1 when no match; avoid under set -e)
	_num_contexts=$(echo "${_contexts}" | grep -c . 2>/dev/null) || _num_contexts=0

	if [ "${choice}" -lt 1 ] || [ "${choice}" -gt "${_num_contexts}" ]; then
		_gs_print_error "Invalid selection"
		return 1
	fi

	# Get the selected context (1-indexed)
	_context=$(echo "${_contexts}" | sed -n "${choice}p")

	if [ -z "${_context}" ]; then
		_gs_print_error "Failed to get context at index ${choice}"
		return 1
	fi

	echo "${_context}"
}
