#!/bin/sh
# lib/ssh/select_key.sh - Interactive key selection (POSIX-compliant)
# Sourced by git-setup.sh - requires GIT_SETUP_USE_COLOR, colors.sh, GS_KEY_INFO_FILE
# Required functions: _gs_prompt, _gs_print_error, _gs_get_key_count, _gs_get_key_at_index

# Interactive key selection from discovered keys
# Usage: selected=$(_gs_select_key "context_name")
# Returns: key name or empty string for "generate new"
# All prompts/menu go to stderr so only the selected key is captured on stdout.
_gs_select_key() {
	_context="$1"
	_selected_key=""
	_use_color="${GIT_SETUP_USE_COLOR:-true}"
	_ssh_dir="${GIT_SETUP_SSH_DIR:-$HOME/.ssh}"

	if [ "$_use_color" = "true" ]; then
		printf "${_COLOR_CYAN}Select SSH key for '%s' identity:${_COLOR_RESET}\n" "$_context" >&2
		printf "${_COLOR_GRAY}Reuse keeps the key unchanged.${_COLOR_RESET}\n" >&2
		printf "${_COLOR_GRAY}Generate new creates %s/%s_ed25519 and will prompt before overwrite.${_COLOR_RESET}\n" "$_ssh_dir" "$_context" >&2
	else
		printf "Select SSH key for '%s' identity:\n" "$_context" >&2
		printf "Reuse keeps the key unchanged.\n" >&2
		printf "Generate new creates %s/%s_ed25519 and will prompt before overwrite.\n" "$_ssh_dir" "$_context" >&2
	fi
	printf "\n" >&2

	_default_key=""
	_i=1
	while IFS='|' read -r _key _type _comment _fp; do
		[ -z "$_key" ] && continue
		[ -z "$_comment" ] && _comment="<no comment>"
		[ -z "$_type" ] && _type="unknown"
		_default_marker=""
		if [ "$_i" -eq 1 ]; then
			_default_marker=" (default: reuse)"
			_default_key="$_key"
		fi

		if [ "$_use_color" = "true" ]; then
			printf "  ${_COLOR_YELLOW}%d)${_COLOR_RESET} %s ${_COLOR_GRAY}[%s] (%s)${_COLOR_RESET}%s\n" "$_i" "$_key" "$_type" "$_comment" "$_default_marker" >&2
		else
			printf "  %d) %s [%s] (%s)%s\n" "$_i" "$_key" "$_type" "$_comment" "$_default_marker" >&2
		fi
		_i=$((_i + 1))
	done <"$GS_KEY_INFO_FILE"

	_generate_label="Generate new key (creates ${_context}_ed25519; asks before overwrite)"
	if [ "$_use_color" = "true" ]; then
		printf "  ${_COLOR_YELLOW}%d)${_COLOR_RESET} ${_COLOR_GREEN}%s${_COLOR_RESET}\n" "$_i" "$_generate_label" >&2
	else
		printf "  %d) %s\n" "$_i" "$_generate_label" >&2
	fi
	printf "\n" >&2

	if [ -n "$_default_key" ]; then
		_gs_prompt "choice" "Enter number (press Enter to reuse $_default_key)" "1"
	else
		_gs_prompt "choice" "Enter number" "1"
	fi

	_key_count=$(_gs_get_key_count)
	_generate_option="$_i"

	# Validate choice is numeric
	case "$choice" in
	'' | *[!0-9]*)
		if [ -n "$_default_key" ]; then
			_gs_print_error "Invalid selection, defaulting to reuse $_default_key"
		else
			_gs_print_error "Invalid selection, defaulting to first key"
		fi
		_selected_key=$(_gs_get_key_at_index 1)
		;;
	*)
		if [ "$choice" -eq "$_generate_option" ]; then
			# Generate new key
			_selected_key=""
		elif [ "$choice" -ge 1 ] && [ "$choice" -lt "$_generate_option" ]; then
			_selected_key=$(_gs_get_key_at_index "$choice")
		else
			if [ -n "$_default_key" ]; then
				_gs_print_error "Invalid selection, defaulting to reuse $_default_key"
			else
				_gs_print_error "Invalid selection, defaulting to first key"
			fi
			_selected_key=$(_gs_get_key_at_index 1)
		fi
		;;
	esac

	# Only the selected key goes to stdout (for command substitution)
	echo "$_selected_key"
}
