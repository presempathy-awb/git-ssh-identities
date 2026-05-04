#!/bin/sh
# lib/ssh/extract_non_andzsh_config.sh - Extract non-managed SSH config entries (POSIX-compliant)
# Sourced by git-setup.sh - requires GIT_SETUP_SSH_CONFIG

# Extract non-managed entries from existing SSH config
# Usage: preserved=$(_gs_extract_non_managed_config)
# Returns: preserved config text on stdout
_gs_extract_non_managed_config() {
	_ssh_config="${GIT_SETUP_SSH_CONFIG:-$HOME/.ssh/config}"

	if [ ! -f "$_ssh_config" ]; then
		return 0
	fi

	# Get content that's not between ANDZSH markers
	_in_managed_block=false
	_skip_global=false
	_preserved=""

	while IFS= read -r _line || [ -n "${_line}" ]; do
		case "$_line" in
		"# GIT_IDENTITIES:"*":START")
			_in_managed_block=true
			continue
			;;
		"# GIT_IDENTITIES:"*":END")
			_in_managed_block=false
			continue
			;;
		esac

		if [ "$_in_managed_block" = "false" ]; then
			# Skip our header comments and global options (we'll regenerate them)
			case "$_line" in
			"# SSH Config - Managed by git-ssh-identities"* | "# ═"* | "# IDENTITY CONFIGURATIONS"* | "# PRESERVED ENTRIES"* | "# Global options"*)
				continue
				;;
			"Host *")
				_skip_global=true
				continue
				;;
			esac

			if [ "$_skip_global" = "true" ]; then
				case "$_line" in
				Host\ * | "")
					if [ "$_line" != "Host *" ]; then
						_skip_global=false
					fi
					;;
				*)
					continue
					;;
				esac
			fi

			_preserved="${_preserved}${_line}
"
		fi
	done <"$_ssh_config"

	echo "$_preserved"
}
