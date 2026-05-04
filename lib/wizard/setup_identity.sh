#!/bin/sh
# Setup a single identity interactively
# Dependencies: core/print_header, core/print_error, core/print_success, core/print_warn, core/print_info, core/print_dry, core/prompt, core/prompt_yn, core/validate_email, core/to_upper, core/get_env_var, core/set_env_var, ssh/discover_existing_keys, ssh/get_key_count, ssh/select_key, ssh/generate_ssh_key, ssh/add_ssh_host_entry, ssh/setup_allowed_signers, git/get_identity_config_value, git/create_identity_gitconfig, git/add_conditional_include, core/save_identity_state, github/get_github_username, github/upload_key_to_github, github/test_github_auth, wizard/print_github_token_instructions, wizard/print_manual_key_instructions

# Usage: _gs_setup_identity "context" "true|false" "true|false"
# Args: context, is_default, has_existing_keys
# Sets: _GS_LAST_IDENTITY_KEY_PATH to the selected/generated key path
_gs_setup_identity() {
	_context="$1"
	_is_default="${2:-false}"
	_has_existing_keys="${3:-false}"

	if [ "$_is_default" = "true" ]; then
		_gs_print_header "Setting up DEFAULT '$_context' identity"
	else
		_gs_print_header "Setting up '$_context' identity"
	fi

	# Collect identity information with validation
	_name_default=$(_gs_get_identity_config_value "$_context" "user.name")
	if [ -z "$_name_default" ] && [ -n "${_GS_LAST_IDENTITY_NAME-}" ]; then
		_name_default="$_GS_LAST_IDENTITY_NAME"
	fi
	if [ -z "$_name_default" ]; then
		_name_default=$(git config --global user.name 2>/dev/null) || _name_default=""
	fi

	if [ -n "$_name_default" ]; then
		_gs_prompt "_name" "Display name for git commits" "$_name_default"
	else
		_gs_prompt "_name" "Display name for git commits (required)"
	fi
	while [ -z "$_name" ]; do
		_gs_print_error "Name is required"
		_gs_prompt "_name" "Display name for git commits (required)"
	done

	_email_default=$(_gs_get_identity_config_value "$_context" "user.email")
	if [ -z "$_email_default" ] && [ -n "${_GS_LAST_IDENTITY_EMAIL-}" ]; then
		_email_default="$_GS_LAST_IDENTITY_EMAIL"
	fi
	if [ -z "$_email_default" ]; then
		_email_default=$(git config --global user.email 2>/dev/null) || _email_default=""
	fi

	if [ -n "$_email_default" ]; then
		_gs_prompt "_email" "Email address for this identity" "$_email_default"
	else
		_gs_prompt "_email" "Email address for this identity (required)"
	fi
	while [ -z "$_email" ]; do
		_gs_print_error "Email is required"
		_gs_prompt "_email" "Email address for this identity (required)"
	done
	_gs_validate_email "$_email"
	_GS_LAST_IDENTITY_NAME="$_name"
	_GS_LAST_IDENTITY_EMAIL="$_email"

	_gs_prompt "_code_dir" "Code directory for this identity (e.g., ~/code/${_context})" "~/code/${_context}"

	# Select or generate SSH key
	_key_path=""

	if [ "$_has_existing_keys" = "true" ]; then
		_key_count=$(_gs_get_key_count)
		if [ "${_key_count:-0}" -gt 0 ]; then
			_selected_key=$(_gs_select_key "$_context")

			if [ -n "$_selected_key" ]; then
				_key_path="$GIT_SETUP_SSH_DIR/$_selected_key"
				_gs_print_success "Using existing key: $_key_path"
			fi
		fi
	fi

	if [ -z "$_key_path" ]; then
		_key_path=$(_gs_generate_ssh_key "$_context" "$_email")
	fi

	# Add SSH config entry
	_gs_add_ssh_host_entry "$_context" "$_key_path" "$_is_default"

	# Create identity-specific gitconfig with signing
	_gs_create_identity_gitconfig "$_context" "$_name" "$_email" "$_key_path"

	# Setup allowed signers for verification
	_gs_setup_allowed_signers "$_email" "$_key_path"

	# Add conditional include only if not already present (don't re-complete)
	_code_dir_exp="$_code_dir"
	case "$_code_dir_exp" in "~/"*) _code_dir_exp="$HOME/${_code_dir_exp#\~/}" ;; "~") _code_dir_exp="$HOME" ;; esac
	case "$_code_dir_exp" in */) ;; *) _code_dir_exp="${_code_dir_exp}/" ;; esac
	_existing_include=$(git config --global --get "includeIf.gitdir:${_code_dir_exp}.path" 2>/dev/null) || true
	if [ -z "${_existing_include}" ] || [ "${_existing_include}" != "${HOME}/.gitconfig-${_context}" ]; then
		_gs_add_conditional_include "$_context" "$_code_dir"
	fi

	# Save state
	_gs_save_identity_state "$_context" "$_key_path" "$_email" "$_name" "$_code_dir" "$_is_default"

	# Ensure code directory exists
	# Expand ~
	case "$_code_dir" in
	"~/"*) _expanded_dir="$HOME/${_code_dir#\~/}" ;;
	"~") _expanded_dir="$HOME" ;;
	*) _expanded_dir="$_code_dir" ;;
	esac

	if [ ! -d "$_expanded_dir" ]; then
		if _gs_prompt_yn "Create directory '$_code_dir'?" "y"; then
			if [ "$GIT_SETUP_DRY_RUN" = "true" ]; then
				_gs_print_dry "Would create directory: $_code_dir"
			else
				if ! mkdir -p "$_expanded_dir"; then
					_gs_print_warn "Failed to create directory: $_code_dir"
				else
					_gs_print_success "Created directory: $_code_dir"
				fi
			fi
		fi
	fi

	# GitHub API upload
	_gs_print_header "GitHub Integration for '$_context'"

	# Convert context to uppercase for token var
	_ctx_upper=$(_gs_to_upper "$_context")
	_token_var="GH_TOKEN_${_ctx_upper}"
	_gh_token=$(_gs_get_env_var "$_token_var")

	if [ -z "$_gh_token" ]; then
		_gs_print_github_token_instructions
		printf '\n'
		_gs_print_info "Configuring GitHub for identity '$_context' (email: $_email). Use a PAT for that GitHub account."
		_gs_print_info "If you're logged into a different GitHub account in your browser, switch to this one before pasting."
		printf '\n'

		if _gs_prompt_yn "Do you have a GitHub PAT for the '$_context' account?"; then
			# Read password silently
			printf 'Paste PAT (hidden): '
			if command -v stty >/dev/null 2>&1; then
				stty -echo 2>/dev/null || true
				read -r _gh_token
				stty echo 2>/dev/null || true
			else
				read -r _gh_token
			fi
			printf '\n'

			if [ -n "$_gh_token" ]; then
				# Verify token before saving
				_username=$(_gs_get_github_username "$_gh_token")
				if [ -n "$_username" ]; then
					_gs_print_success "Token verified for @$_username"
					if _gs_prompt_yn "Is @$_username the correct GitHub account for identity '$_context' ($_email)?" "y"; then
						_gs_set_env_var "$_token_var" "$_gh_token"
						_gs_print_success "Token saved to $GIT_SETUP_ENV_FILE"
					else
						_gs_print_warn "Skipping token save. Wrong account — use a PAT for '$_context' ($_email). Add to .env as $_token_var later if needed."
						_gh_token=""
					fi
				else
					_gs_print_warn "Could not verify token (may still work)"
					if _gs_prompt_yn "Save token anyway?"; then
						_gs_set_env_var "$_token_var" "$_gh_token"
					fi
				fi
			fi
		fi
	else
		_gs_print_info "Found existing token: $_token_var"
		_username=$(_gs_get_github_username "$_gh_token") || true
		if [ -n "$_username" ]; then
			_gs_print_info "Token is for @$_username — make sure that's the correct account for '$_context' ($_email)."
		fi
	fi

	if [ -n "$_gh_token" ]; then
		_gs_upload_key_to_github "$_context" "$_gh_token" "$_key_path"
	else
		_gs_print_manual_key_instructions "$_key_path"
	fi

	# Test connection
	if [ "$_is_default" = "true" ]; then
		_host_alias="github.com"
	else
		_host_alias="github-${_context}"
	fi

	printf '\n'
	_gs_print_info "Testing SSH connection to GitHub ($_host_alias)..."

	if [ "$GIT_SETUP_DRY_RUN" != "true" ] && _gs_test_github_auth "$_host_alias"; then
		_gs_print_success "Authentication successful!"
	else
		_gs_print_warn "Authentication test inconclusive. Try manually: ssh -T git@${_host_alias}"
	fi

	# Store the key path for callers
	_GS_LAST_IDENTITY_KEY_PATH="$_key_path"
	return 0
}
