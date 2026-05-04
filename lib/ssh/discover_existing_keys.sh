#!/bin/sh
# lib/ssh/discover_existing_keys.sh - Discover existing SSH keys (POSIX-compliant)
# Sourced by git-setup.sh - requires GIT_SETUP_SSH_DIR, GIT_SETUP_USE_COLOR, colors.sh
# Required functions: _gs_print_info, _gs_print_warn, _gs_print_success, _gs_mktemp_tracked, _gs_basename
# Populates: GS_EXISTING_KEYS_FILE and GS_KEY_INFO_FILE

# Discover existing SSH keys in the SSH directory
# Usage: _gs_discover_existing_keys
# Returns: 0 if keys found, 1 if no keys found
_gs_discover_existing_keys() {
	_ssh_dir="${GIT_SETUP_SSH_DIR:-$HOME/.ssh}"
	_use_color="${GIT_SETUP_USE_COLOR:-true}"

	_gs_print_info "Scanning for existing SSH keys in $_ssh_dir..."

	# Create temp files to store key information
	GS_EXISTING_KEYS_FILE=$(_gs_mktemp_tracked) || GS_EXISTING_KEYS_FILE=""
	GS_KEY_INFO_FILE=$(_gs_mktemp_tracked) || GS_KEY_INFO_FILE=""
	[ -z "$GS_EXISTING_KEYS_FILE" ] || [ -z "$GS_KEY_INFO_FILE" ] && { _gs_print_warn "Failed to create temp files"; return 1; }

	# Clear any previous data
	: >"$GS_EXISTING_KEYS_FILE"
	: >"$GS_KEY_INFO_FILE"

	_key_count=0

	for _pub_key in "$_ssh_dir"/*.pub; do
		[ ! -f "$_pub_key" ] && continue

		_priv_key="${_pub_key%.pub}"
		[ ! -f "$_priv_key" ] && continue

		_key_name=$(_gs_basename "$_priv_key") || _key_name=""
		_key_content=$(cat "$_pub_key" 2>/dev/null) || _key_content=""
		_key_type=$(echo "$_key_content" | awk '{print $1}') || _key_type=""
		_comment=$(echo "$_key_content" | awk '{print $NF}') || _comment=""

		# Get fingerprint for identification
		_fingerprint=$(ssh-keygen -lf "$_pub_key" 2>/dev/null | awk '{print $2}') || _fingerprint=""

		# Store key name
		echo "$_key_name" >>"$GS_EXISTING_KEYS_FILE"

		# Store key info (format: name|type|comment|fingerprint)
		echo "${_key_name}|${_key_type}|${_comment}|${_fingerprint}" >>"$GS_KEY_INFO_FILE"

		_key_count=$((_key_count + 1))
	done

	if [ "$_key_count" -eq 0 ]; then
		_gs_print_warn "No existing SSH key pairs found"
		return 1
	fi

	printf "\n"
	_gs_print_success "Found $_key_count SSH key pair(s):"
	printf "\n"

	_i=1
	while IFS='|' read -r _key _type _comment _fp; do
		[ -z "$_key" ] && continue
		[ -z "$_comment" ] && _comment="<no comment>"
		[ -z "$_type" ] && _type="unknown"

		if [ "$_use_color" = "true" ]; then
			printf "  ${_COLOR_YELLOW}%d)${_COLOR_RESET} %s\n" "$_i" "$_key"
			printf "     ${_COLOR_GRAY}Type: %s | Comment: %s${_COLOR_RESET}\n" "$_type" "$_comment"
			[ -n "$_fp" ] && printf "     ${_COLOR_GRAY}Fingerprint: %s${_COLOR_RESET}\n" "$_fp"
		else
			printf "  %d) %s\n" "$_i" "$_key"
			printf "     Type: %s | Comment: %s\n" "$_type" "$_comment"
			[ -n "$_fp" ] && printf "     Fingerprint: %s\n" "$_fp"
		fi
		_i=$((_i + 1))
	done <"$GS_KEY_INFO_FILE"
	printf "\n"

	return 0
}
