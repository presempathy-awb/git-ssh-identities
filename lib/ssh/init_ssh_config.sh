#!/bin/sh
# lib/ssh/init_ssh_config.sh - Initialize SSH config with global settings (POSIX-compliant)
# Sourced by git-setup.sh - requires GIT_SETUP_SSH_CONFIG, GIT_SETUP_DRY_RUN
# Required functions: _gs_create_backup, _gs_extract_non_managed_config, _gs_print_dry, _gs_print_info, _gs_print_error, _gs_print_success, _gs_sed_inplace, _gs_validate_ssh_config

# Initialize SSH config with global settings
# Usage: _gs_init_ssh_config
# Returns: 0 on success, 1 on failure
_gs_init_ssh_config() {
	_ssh_config="${GIT_SETUP_SSH_CONFIG:-$HOME/.ssh/config}"
	_dry_run="${GIT_SETUP_DRY_RUN:-false}"

	# Backup existing config
	_gs_create_backup "$_ssh_config" "ssh_config"

	# Extract non-managed entries to preserve
	_preserved=$(_gs_extract_non_managed_config)

	if [ "$_dry_run" = "true" ]; then
		_gs_print_dry "Would create fresh SSH config: $_ssh_config"
		return 0
	fi

	# Detect if running on macOS for Keychain support
	_is_macos=false
	[ "$(uname)" = "Darwin" ] && _is_macos=true

	# Create new config with global options
	if [ "$_is_macos" = "true" ]; then
		# macOS-specific config with Keychain support
		cat >"$_ssh_config" <<'SSHCONFIG'
# SSH Config - Managed by git-ssh-identities git-setup
# Last updated: DATE_PLACEHOLDER
# ═══════════════════════════════════════════════════════════════════════════════

# Global options
Host *
    AddKeysToAgent yes
    UseKeychain yes
    IdentitiesOnly yes
    # Timeout for connections (useful for slow networks)
    ConnectTimeout 10
    # Keep connections alive
    ServerAliveInterval 60
    ServerAliveCountMax 3
    # Security: Use strong algorithms only
    KexAlgorithms curve25519-sha256,curve25519-sha256@libssh.org
    HostKeyAlgorithms ssh-ed25519,rsa-sha2-512,rsa-sha2-256

SSHCONFIG
		if [ $? -ne 0 ]; then
			_gs_print_error "Failed to write SSH config: $_ssh_config"
			return 1
		fi
	else
		# Linux/other config
		cat >"$_ssh_config" <<'SSHCONFIG'
# SSH Config - Managed by git-ssh-identities git-setup
# Last updated: DATE_PLACEHOLDER
# ═══════════════════════════════════════════════════════════════════════════════

# Global options
Host *
    AddKeysToAgent yes
    IdentitiesOnly yes
    # Timeout for connections (useful for slow networks)
    ConnectTimeout 10
    # Keep connections alive
    ServerAliveInterval 60
    ServerAliveCountMax 3
    # Security: Use strong algorithms only
    KexAlgorithms curve25519-sha256,curve25519-sha256@libssh.org
    HostKeyAlgorithms ssh-ed25519,rsa-sha2-512,rsa-sha2-256

SSHCONFIG
		if [ $? -ne 0 ]; then
			_gs_print_error "Failed to write SSH config: $_ssh_config"
			return 1
		fi
	fi

	if [ "$_is_macos" = "true" ]; then
		_gs_print_info "macOS detected: Added UseKeychain for SSH key persistence"
	fi

	# Replace date placeholder
	_date_now=$(date '+%Y-%m-%d %H:%M:%S')
	_gs_sed_inplace "s/DATE_PLACEHOLDER/$_date_now/" "$_ssh_config" || return 1

	# Add back any preserved non-managed entries
	_trimmed_preserved=$(echo "$_preserved" | tr -d ' \t\n')
	if [ -n "$_trimmed_preserved" ]; then
		cat >>"$_ssh_config" <<PRESERVED
# ═══════════════════════════════════════════════════════════════════════════════
# PRESERVED ENTRIES (from previous config)
# ═══════════════════════════════════════════════════════════════════════════════
$_preserved
PRESERVED
		if [ $? -ne 0 ]; then
			_gs_print_error "Failed to append preserved entries to SSH config"
			return 1
		fi
	fi

	cat >>"$_ssh_config" <<'SSHCONFIG'
# ═══════════════════════════════════════════════════════════════════════════════
# IDENTITY CONFIGURATIONS (auto-generated below)
# ═══════════════════════════════════════════════════════════════════════════════
SSHCONFIG
	if [ $? -ne 0 ]; then
		_gs_print_error "Failed to append identity section header to SSH config"
		return 1
	fi
	chmod 600 "$_ssh_config" || return 1

	# Validate SSH config syntax
	if ! _gs_validate_ssh_config; then
		_gs_print_error "SSH config validation failed after creation"
		return 1
	fi

	_gs_print_success "Created SSH config: $_ssh_config"
	return 0
}
