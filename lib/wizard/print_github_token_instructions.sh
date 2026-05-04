#!/bin/sh
# Print GitHub token instructions
# No dependencies

_gs_print_github_token_instructions() {
	if [ "$GIT_SETUP_USE_COLOR" = "true" ]; then
		printf '\033[33mTo automatically upload your SSH key to GitHub:\033[0m\n'
		printf '  1. Visit: \033[34mhttps://github.com/settings/tokens?type=beta\033[0m\n'
		printf '  2. Click "Generate new token" and choose \033[36mFine-grained\033[0m\n'
		printf '  3. On the token form, find the \033[36mPermissions\033[0m section\n'
		printf '  4. Under Permissions, use the \033[36mAccount permissions\033[0m tab/section (not "Repository permissions"). If you only see repository permissions, scroll down — Account permissions is a separate block on the same page.\n'
		printf '  5. In Account permissions, set:\n'
		printf '     • \033[32mGit SSH keys\033[0m: \033[32mRead and write\033[0m (required for key upload)\n'
		printf '     • SSH signing keys: No access or Read and write (optional, for commit signing)\n'
		printf '  \033[33mPermissions summary — your token must have:\033[0m\n'
		printf '     Account permissions: Git SSH keys = Read and write. Repository permissions: none required.\n'
	else
		printf 'To automatically upload your SSH key to GitHub:\n'
		printf '  1. Visit: https://github.com/settings/tokens?type=beta\n'
		printf '  2. Click "Generate new token" and choose Fine-grained\n'
		printf '  3. On the token form, find the Permissions section\n'
		printf '  4. Under Permissions, use the Account permissions tab/section (not "Repository permissions"). If you only see repository permissions, scroll down — Account permissions is a separate block on the same page.\n'
		printf '  5. In Account permissions, set:\n'
		printf '     • Git SSH keys: Read and write (required for key upload)\n'
		printf '     • SSH signing keys: No access or Read and write (optional, for commit signing)\n'
		printf '  Permissions summary — your token must have:\n'
		printf '     Account permissions: Git SSH keys = Read and write. Repository permissions: none required.\n'
	fi
}
