#!/bin/sh
# tests/test_git.sh - Tests for git signing helpers
# Tests ensure_global_gpg_format_ssh and show_signing_format_status with HOME isolation

TEST_DIR="$(cd "$(dirname "$0")" && pwd)"
LIB_DIR="${TEST_DIR}/../lib"
GIT_LIB="${LIB_DIR}/git"
UI_LIB="${LIB_DIR}/ui"
LOG_LIB="${LIB_DIR}/log"

. "${TEST_DIR}/test_helpers.sh"

# Log stubs (required by UI print functions)
. "${LOG_LIB}/log.sh"
. "${LOG_LIB}/log_info.sh"
. "${LOG_LIB}/log_warn.sh"
. "${LOG_LIB}/log_error.sh"

# UI print functions (required by show_signing_format_status)
. "${UI_LIB}/colors.sh"
. "${UI_LIB}/print_header.sh"
. "${UI_LIB}/print_info.sh"
. "${UI_LIB}/print_success.sh"
. "${UI_LIB}/print_warn.sh"
. "${UI_LIB}/print_error.sh"

# Git signing helpers
. "${GIT_LIB}/ensure_global_gpg_format_ssh.sh"
. "${GIT_LIB}/show_signing_format_status.sh"

# ============================================================
# Test Suite: _gs_ensure_global_gpg_format_ssh
# ============================================================

test_suite "_gs_ensure_global_gpg_format_ssh"

test_case "ensure_global_gpg_format_ssh sets gpg.format to ssh when unset"
test_setup
HOME="${TEST_TEMP_DIR}"
export HOME
# No .gitconfig yet
_gs_ensure_global_gpg_format_ssh
_val=$(git config --global gpg.format 2>/dev/null) || true
assert_equals "ssh" "${_val}" "gpg.format should be ssh after ensure"
test_teardown

test_case "ensure_global_gpg_format_ssh does not overwrite when already ssh"
test_setup
HOME="${TEST_TEMP_DIR}"
export HOME
git config --global gpg.format ssh 2>/dev/null || true
_gs_ensure_global_gpg_format_ssh
_val=$(git config --global gpg.format 2>/dev/null) || true
assert_equals "ssh" "${_val}" "gpg.format should remain ssh"
test_teardown

test_case "ensure_global_gpg_format_ssh does not change other format (e.g. openpgp)"
test_setup
HOME="${TEST_TEMP_DIR}"
export HOME
git config --global gpg.format openpgp 2>/dev/null || true
_gs_ensure_global_gpg_format_ssh
_val=$(git config --global gpg.format 2>/dev/null) || true
assert_equals "openpgp" "${_val}" "gpg.format should remain openpgp when already set"
test_teardown

# ============================================================
# Test Suite: _gs_show_signing_format_status
# ============================================================

test_suite "_gs_show_signing_format_status"

test_case "show_signing_format_status prints line containing SSH when format is ssh"
test_setup
HOME="${TEST_TEMP_DIR}"
export HOME
GIT_SETUP_USE_COLOR=false
git config --global gpg.format ssh 2>/dev/null || true
_output=$(_gs_show_signing_format_status 2>&1)
assert_contains "${_output}" "Git signing format" "Should print signing format line"
assert_contains "${_output}" "SSH" "Should show SSH when format is ssh"
test_teardown

test_case "show_signing_format_status sets gpg.format to ssh when unset then prints"
test_setup
HOME="${TEST_TEMP_DIR}"
export HOME
GIT_SETUP_USE_COLOR=false
# No .gitconfig
_output=$(_gs_show_signing_format_status 2>&1)
_val=$(git config --global gpg.format 2>/dev/null) || true
assert_equals "ssh" "${_val}" "gpg.format should be ssh after show_signing_format_status"
assert_contains "${_output}" "Git signing format" "Should print signing format line"
test_teardown

test_case "show_signing_format_status prints warn when format unset and set fails"
test_setup
# Use a read-only dir so git config --global fails
HOME="${TEST_TEMP_DIR}"
export HOME
mkdir -p "${TEST_TEMP_DIR}"
chmod 444 "${TEST_TEMP_DIR}" 2>/dev/null || true
# Restore perms on teardown so rm -rf succeeds (even if assertion fails)
_ro_dir="${TEST_TEMP_DIR}"
trap 'chmod 755 "${_ro_dir}" 2>/dev/null || true' EXIT
GIT_SETUP_USE_COLOR=false
_output=$(_gs_show_signing_format_status 2>&1)
# When set fails we only print the warn line (no "Git signing format" line)
assert_contains "${_output}" "gpg.format" "Should mention gpg.format (warn or success line)"
trap - EXIT
chmod 755 "${TEST_TEMP_DIR}" 2>/dev/null || true
test_teardown

# ============================================================
# Summary
# ============================================================

test_summary
