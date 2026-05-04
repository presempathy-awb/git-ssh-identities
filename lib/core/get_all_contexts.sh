#!/bin/sh
# lib/core/get_all_contexts.sh - Get all context names (POSIX-compliant)
# Sourced by git-setup.sh - requires GIT_SETUP_STATE_FILE, GIT_SETUP_SSH_CONFIG

# Get all context names (one per line)
# Usage: _gs_get_all_contexts | while read ctx; do ...; done
_gs_get_all_contexts() {
	# #region agent log
	_state_exists=0; [ -f "$GIT_SETUP_STATE_FILE" ] && _state_exists=1
	_debug_log="${GIT_IDENTITIES_ROOT:-.}/debug.log"
	mkdir -p "$(dirname "$_debug_log")" 2>/dev/null || true
	printf '%s\n' "{\"location\":\"get_all_contexts.sh:entry\",\"message\":\"get_all_contexts\",\"hypothesisId\":\"A\",\"data\":{\"state_file_exists\":$_state_exists},\"timestamp\":$(date +%s)000,\"sessionId\":\"debug-session\",\"runId\":\"run1\"}" >> "$_debug_log" 2>/dev/null || true
	printf '%s\n' "{\"location\":\"get_all_contexts.sh:entry\",\"message\":\"get_all_contexts\",\"hypothesisId\":\"A\",\"data\":{\"state_file_exists\":$_state_exists},\"timestamp\":$(date +%s)000,\"sessionId\":\"debug-session\",\"runId\":\"run1\"}" >> ${GIT_IDENTITIES_ROOT:-.}/debug-run.log 2>/dev/null || true
	# #endregion
	if [ ! -f "$GIT_SETUP_STATE_FILE" ]; then
		# Fall back to parsing SSH config (grep exits 1 when no match; avoid breaking set -e)
		if [ -f "$GIT_SETUP_SSH_CONFIG" ]; then
			grep "^# GIT_IDENTITIES:" "$GIT_SETUP_SSH_CONFIG" 2>/dev/null |
				sed 's/# GIT_IDENTITIES:\([^:]*\):START/\1/' |
				grep -v "END" || true
		fi
		return 0
	fi

	_out=$(awk -F'=' '/^context=/ {print $2}' "$GIT_SETUP_STATE_FILE" | awk '{print $1}' || true)
	# #region agent log
	_linecount=$(echo "$_out" | grep -c . 2>/dev/null) || _linecount=0
	_dlog_line="{\"location\":\"get_all_contexts.sh:after_awk\",\"message\":\"contexts_from_state\",\"hypothesisId\":\"A\",\"data\":{\"line_count\":$_linecount},\"timestamp\":$(date +%s)000,\"sessionId\":\"debug-session\",\"runId\":\"run1\"}"
	printf '%s\n' "$_dlog_line" >> ${GIT_IDENTITIES_ROOT:-.}/debug.log 2>/dev/null
	printf '%s\n' "$_dlog_line" >> /tmp/git-ssh-identities-debug.log 2>/dev/null
	printf '%s\n' "$_dlog_line" >> ${GIT_IDENTITIES_ROOT:-.}/debug-run.log 2>/dev/null
	# #endregion
	echo "$_out"
	return 0
}
