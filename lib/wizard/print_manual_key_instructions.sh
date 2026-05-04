#!/bin/sh
# Print manual key upload instructions
# Dependencies: core/print_warn

_gs_print_manual_key_instructions() {
	_key_path="$1"

	_gs_print_warn "Skipping GitHub upload. You'll need to manually add the SSH key:"
	if [ "$GIT_SETUP_USE_COLOR" = "true" ]; then
		printf '  1. Copy your public key:\n'
		printf '     \033[36mcat %s.pub\033[0m\n' "$_key_path"
		printf '  2. Add it at: \033[34mhttps://github.com/settings/ssh/new\033[0m\n'
	else
		printf '  1. Copy your public key:\n'
		printf '     cat %s.pub\n' "$_key_path"
		printf '  2. Add it at: https://github.com/settings/ssh/new\n'
	fi
}
