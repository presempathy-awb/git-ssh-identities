#!/bin/sh
# lib/core/load_identity_state.sh - Load identity state from state file (POSIX-compliant)
# Sourced by git-setup.sh - requires GIT_SETUP_STATE_FILE

# Load identity state from state file
# Usage: state=$(_gs_load_identity_state "context")
_gs_load_identity_state() {
	_context="$1"
	# #region agent log
	_ts=$(date +%s)000 2>/dev/null || _ts=0
	_ctx_len=${#_context}
	_dlog_line="{\"location\":\"load_identity_state.sh:entry\",\"message\":\"load_identity_state\",\"hypothesisId\":\"C\",\"data\":{\"context_len\":$_ctx_len},\"timestamp\":$_ts,\"sessionId\":\"debug-session\",\"runId\":\"run1\"}"
	printf '%s\n' "$_dlog_line" >> ${GIT_IDENTITIES_ROOT:-.}/debug.log 2>/dev/null
	printf '%s\n' "$_dlog_line" >> /tmp/git-ssh-identities-debug.log 2>/dev/null
	printf '%s\n' "$_dlog_line" >> ${GIT_IDENTITIES_ROOT:-.}/debug-run.log 2>/dev/null
	# #endregion
	if [ ! -f "$GIT_SETUP_STATE_FILE" ]; then
		return 0
	fi

	grep "^context=$_context " "$GIT_SETUP_STATE_FILE" 2>/dev/null || true
}
