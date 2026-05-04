#!/bin/sh
# lib/core/save_identity_state.sh - Save identity state to state file (POSIX-compliant)
# Sourced by git-setup.sh - requires GIT_SETUP_STATE_FILE, GIT_SETUP_DRY_RUN
# Required functions: _gs_print_dry, _gs_print_error, _gs_mktemp_tracked

# Save identity state to state file
# Usage: _gs_save_identity_state "context" "key_path" "email" "name" "code_dir" "is_default"
_gs_save_identity_state() {
	_context="$1"
	_key_path="$2"
	_email="$3"
	_name="$4"
	_code_dir="$5"
	_is_default="$6"
	# #region agent log
	_ts=$(date +%s)000 2>/dev/null || _ts=0
	_name_has_quote=0; case "${_name}" in *\"*) _name_has_quote=1 ;; esac
	_dlog_line="{\"location\":\"save_identity_state.sh:entry\",\"message\":\"save_identity_state\",\"hypothesisId\":\"E\",\"data\":{\"name_len\":${#_name},\"name_has_quote\":$_name_has_quote},\"timestamp\":$_ts,\"sessionId\":\"debug-session\",\"runId\":\"run1\"}"
	printf '%s\n' "$_dlog_line" >> ${GIT_IDENTITIES_ROOT:-.}/debug.log 2>/dev/null
	printf '%s\n' "$_dlog_line" >> /tmp/git-ssh-identities-debug.log 2>/dev/null
	printf '%s\n' "$_dlog_line" >> ${GIT_IDENTITIES_ROOT:-.}/debug-run.log 2>/dev/null
	# #endregion
	if [ "${GIT_SETUP_DRY_RUN:-false}" = "true" ]; then
		_gs_print_dry "Would save identity state for '$_context'"
		return 0
	fi

	# Create or update state file (simple key=value format)
	# Sanitize name so double-quotes don't break the name="..." field (parsers expect no internal ")
	_name_safe=$(printf '%s' "${_name}" | sed 's/"/'"'"'/g')
	_temp_file=$(_gs_mktemp_tracked) || _temp_file=""
	[ -z "${_temp_file}" ] && { _gs_print_error "Failed to create temp file"; return 1; }
	_found=false

	if [ -f "$GIT_SETUP_STATE_FILE" ]; then
		while IFS= read -r _line || [ -n "${_line}" ]; do
			case "$_line" in
			"context=$_context"*)
				_found=true
				echo "context=$_context key=$_key_path email=$_email name=\"${_name_safe}\" dir=$_code_dir default=$_is_default" >>"$_temp_file"
				;;
			*)
				echo "$_line" >>"$_temp_file"
				;;
			esac
		done <"$GIT_SETUP_STATE_FILE"
	fi

	if [ "$_found" = "false" ]; then
		echo "context=$_context key=$_key_path email=$_email name=\"${_name_safe}\" dir=$_code_dir default=$_is_default" >>"$_temp_file"
	fi

	if ! mv "$_temp_file" "$GIT_SETUP_STATE_FILE"; then
		_gs_print_error "Failed to save identity state"
		return 1
	fi
	chmod 600 "$GIT_SETUP_STATE_FILE"
}
