#!/bin/sh
# lib/github/upload_key_to_github.sh - Upload SSH key to GitHub (POSIX sh)
# Source this file after output.sh
#
# Required variables (set by main script):
#   GIT_SETUP_DRY_RUN     - Boolean for dry-run mode
#
# Required functions:
#   _gs_print_*(), _gs_log_*() - from lib/output.sh

# Source guard - only load once
case "${_GS_SOURCED_LIBS-}" in
*:upload_key_to_github:*) return 0 2>/dev/null || exit 0 ;;
esac
_GS_SOURCED_LIBS="${_GS_SOURCED_LIBS-}:upload_key_to_github:"

# ═══════════════════════════════════════════════════════════════════════════════
# UPLOAD SSH KEY TO GITHUB
# ═══════════════════════════════════════════════════════════════════════════════

# Upload SSH key to GitHub
# Usage: _gs_upload_key_to_github "context" "$token" "/path/to/key"
_gs_upload_key_to_github() {
	_context="$1"
	_token="$2"
	_key_path="$3"
	_dry_run="${GIT_SETUP_DRY_RUN:-false}"

	_pub_key="${_key_path}.pub"

	# Normalize pub_key path
	case "${_key_path}" in
	*.pub) _pub_key="${_key_path}" ;;
	*) _pub_key="${_key_path}.pub" ;;
	esac

	if [ ! -f "${_pub_key}" ]; then
		_gs_print_error "Public key not found: ${_pub_key}"
		return 1
	fi

	if [ "${_dry_run}" = "true" ]; then
		_gs_print_dry "Would upload ${_pub_key} to GitHub"
		return 0
	fi

	_key_content=$(cat "${_pub_key}") || {
		_gs_print_error "Failed to read public key"
		return 1
	}

	if [ -z "${_key_content}" ]; then
		_gs_print_error "Public key file is empty"
		return 1
	fi

	_hostname=$(hostname 2>/dev/null || echo "unknown")
	_title="git-identities-${_context}-${_hostname}-$(date +%Y%m%d)"

	_gs_print_info "Uploading SSH key to GitHub..."

	_response=$(curl -s -w "\n%{http_code}" -L -X POST \
		--connect-timeout 10 --max-time 60 \
		-H "Authorization: Bearer ${_token}" \
		-H "Accept: application/vnd.github+json" \
		-H "X-GitHub-Api-Version: 2022-11-28" \
		https://api.github.com/user/keys \
		-d "{\"title\":\"${_title}\",\"key\":\"${_key_content}\"}") || {
		_gs_print_error "Failed to connect to GitHub API"
		_gs_log_error "curl failed when uploading key for ${_context}"
		return 1
	}

	_http_code=$(echo "${_response}" | tail -n1)
	_body=$(echo "${_response}" | sed '$d')

	if [ "${_http_code}" = "201" ]; then
		_gs_print_success "SSH key uploaded to GitHub successfully!"
		_gs_log_info "Uploaded SSH key for ${_context} to GitHub"
		return 0
	elif [ "${_http_code}" = "422" ] && echo "${_body}" | grep -q "key is already in use"; then
		_gs_print_warn "This SSH key is already registered with GitHub"
		return 0
	elif [ "${_http_code}" = "403" ]; then
		_gs_print_error "Failed to upload key (HTTP 403)"
		_gs_print_error "Response: ${_body}"
		_gs_print_warn "PAT must have Account permission 'Git SSH keys' (Read and write). 'SSH signing keys' or repository-only permissions are not enough."
		_gs_print_info "Fix: GitHub token form → Permissions section → Account permissions (tab/section, not Repository permissions) → set Git SSH keys = Read and write."
		_gs_print_info "Required: Account permissions: Git SSH keys = Read and write. Repository permissions: none."
		_gs_print_info "Docs: https://docs.github.com/en/rest/users/keys"
		_gs_log_error "Failed to upload key for ${_context}: HTTP 403"
		return 1
	else
		_gs_print_error "Failed to upload key (HTTP ${_http_code})"
		_gs_print_error "Response: ${_body}"
		_gs_log_error "Failed to upload key for ${_context}: HTTP ${_http_code}"
		return 1
	fi
}
