#!/bin/sh
# Print wizard completion summary
# Dependencies: core/print_header

# Usage: _gs_print_wizard_summary contexts_file keys_file default_context
_gs_print_wizard_summary() {
	_contexts_file="$1"
	_keys_file="$2"
	_default_context="$3"
	_use_color="${GIT_SETUP_USE_COLOR:-true}"

	_gs_print_header "Setup Complete!"

	if [ "$_use_color" = "true" ]; then
		printf '\033[32mYour identities are configured:\033[0m\n'
	else
		printf 'Your identities are configured:\n'
	fi
	printf '\n'

	while IFS= read -r _ctx; do
		[ -z "$_ctx" ] && continue

		_is_def=""
		if [ "$_ctx" = "$_default_context" ]; then
			_is_def=" (DEFAULT)"
		fi

		# Look up key path from keys file (grep exits 1 when no match; avoid under set -e)
		_key_path=$(grep "^${_ctx}|" "$_keys_file" 2>/dev/null | cut -d'|' -f2) || true

		if [ "$_use_color" = "true" ]; then
			printf '  \033[36m%s\033[0m%s\n' "$_ctx" "$_is_def"
			printf '    SSH Key:    %s\n' "$_key_path"
			printf '    Git Config: ~/.gitconfig-%s\n' "$_ctx"

			if [ "$_ctx" = "$_default_context" ]; then
				printf '    Clone with: \033[33mgit clone git@github.com:user/repo.git\033[0m\n'
			else
				printf '    Clone with: \033[33mgit clone git@github-%s:user/repo.git\033[0m\n' "$_ctx"
			fi
		else
			printf '  %s%s\n' "$_ctx" "$_is_def"
			printf '    SSH Key:    %s\n' "$_key_path"
			printf '    Git Config: ~/.gitconfig-%s\n' "$_ctx"

			if [ "$_ctx" = "$_default_context" ]; then
				printf '    Clone with: git clone git@github.com:user/repo.git\n'
			else
				printf '    Clone with: git clone git@github-%s:user/repo.git\n' "$_ctx"
			fi
		fi
		printf '\n'
	done <"$_contexts_file"

	if [ "$_use_color" = "true" ]; then
		printf '\033[34mFiles created/modified:\033[0m\n'
		printf '  SSH Config:  %s\n' "$GIT_SETUP_SSH_CONFIG"
		printf '  Backups:     %s\n' "$GIT_SETUP_BACKUP_DIR"
		printf '  Log:         %s\n' "$GIT_SETUP_LOG_FILE"
	else
		printf 'Files created/modified:\n'
		printf '  SSH Config:  %s\n' "$GIT_SETUP_SSH_CONFIG"
		printf '  Backups:     %s\n' "$GIT_SETUP_BACKUP_DIR"
		printf '  Log:         %s\n' "$GIT_SETUP_LOG_FILE"
	fi
	printf '\n'

	if [ "$_use_color" = "true" ]; then
		printf '\033[34mQuick reference:\033[0m\n'
		printf '  • List identities:  \033[36m./git-setup.sh --list\033[0m\n'
		printf '  • Test connections: \033[36m./git-setup.sh --test\033[0m\n'
		printf '  • Add identity:     \033[36m./git-setup.sh --add\033[0m\n'
		printf '  • Rotate key:       \033[36m./git-setup.sh --rotate\033[0m\n'
		printf '  • Run diagnostics:  \033[36m./git-setup.sh --diagnose\033[0m\n'
	else
		printf 'Quick reference:\n'
		printf '  • List identities:  ./git-setup.sh --list\n'
		printf '  • Test connections: ./git-setup.sh --test\n'
		printf '  • Add identity:     ./git-setup.sh --add\n'
		printf '  • Rotate key:       ./git-setup.sh --rotate\n'
		printf '  • Run diagnostics:  ./git-setup.sh --diagnose\n'
	fi
	printf '\n'

	if [ "$_use_color" = "true" ]; then
		printf '\033[34mTip:\033[0m When cloning repos, use the appropriate host:\n'
		printf '  • Default (%s):  git@github.com:user/repo.git\n' "$_default_context"
	else
		printf 'Tip: When cloning repos, use the appropriate host:\n'
		printf '  • Default (%s):  git@github.com:user/repo.git\n' "$_default_context"
	fi

	while IFS= read -r _ctx; do
		[ -z "$_ctx" ] && continue
		if [ "$_ctx" != "$_default_context" ]; then
			printf '  • %s:  git@github-%s:user/repo.git\n' "$_ctx" "$_ctx"
		fi
	done <"$_contexts_file"

	printf '\n'
	if [ "$_use_color" = "true" ]; then
		printf '\033[34mTip:\033[0m Your identity switches automatically based on directory:\n'
	else
		printf 'Tip: Your identity switches automatically based on directory:\n'
	fi

	while IFS= read -r _ctx; do
		[ -z "$_ctx" ] && continue
		printf '  • ~/code/%s/ → uses %s identity\n' "$_ctx" "$_ctx"
	done <"$_contexts_file"

	printf '\n'
	if [ "$_use_color" = "true" ]; then
		printf '\033[34mTip:\033[0m Commits are now signed with SSH! Verify with: git log --show-signature\n'
	else
		printf 'Tip: Commits are now signed with SSH! Verify with: git log --show-signature\n'
	fi
}
