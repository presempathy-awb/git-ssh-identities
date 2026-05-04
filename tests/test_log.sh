#!/bin/sh
# tests/test_log.sh - Comprehensive tests for log library functions
# Tests logging functionality with different levels and error conditions

# Get the directory of this test file
TEST_DIR="$(cd "$(dirname "$0")" && pwd)"
LIB_DIR="${TEST_DIR}/../lib/log"

# Load test helpers
. "${TEST_DIR}/test_helpers.sh"

# Source log functions
. "${LIB_DIR}/log.sh"
. "${LIB_DIR}/log_info.sh"
. "${LIB_DIR}/log_warn.sh"
. "${LIB_DIR}/log_error.sh"

# ============================================================
# Test Suite: _gs_log
# ============================================================

test_suite "_gs_log"

test_case "_gs_log writes message to log file"
test_setup
GIT_SETUP_LOG_FILE="${TEST_TEMP_DIR}/test.log"
_gs_log "INFO" "Test message"
assert_file_exists "${GIT_SETUP_LOG_FILE}" "Log file should be created"
assert_contains "$(cat "${GIT_SETUP_LOG_FILE}")" "INFO" "Log should contain level"
assert_contains "$(cat "${GIT_SETUP_LOG_FILE}")" "Test message" "Log should contain message"
test_teardown

test_case "_gs_log includes timestamp in log entry"
test_setup
GIT_SETUP_LOG_FILE="${TEST_TEMP_DIR}/test.log"
_gs_log "INFO" "Message with timestamp"
log_content=$(cat "${GIT_SETUP_LOG_FILE}")
# Check for timestamp format: [YYYY-MM-DD HH:MM:SS]
assert_contains "${log_content}" "2026" "Log should contain year"
assert_contains "${log_content}" "[" "Log should have opening bracket"
assert_contains "${log_content}" "]" "Log should have closing bracket"
test_teardown

test_case "_gs_log handles multiple arguments"
test_setup
GIT_SETUP_LOG_FILE="${TEST_TEMP_DIR}/test.log"
_gs_log "INFO" "Multiple" "arguments" "combined"
log_content=$(cat "${GIT_SETUP_LOG_FILE}")
assert_contains "${log_content}" "Multiple arguments combined" "Should combine all arguments"
test_teardown

test_case "_gs_log appends to existing log file"
test_setup
GIT_SETUP_LOG_FILE="${TEST_TEMP_DIR}/test.log"
_gs_log "INFO" "First message"
_gs_log "WARN" "Second message"
line_count=$(wc -l <"${GIT_SETUP_LOG_FILE}")
assert_true "[ ${line_count} -eq 2 ]" "Should have two log entries"
test_teardown

test_case "_gs_log handles empty message"
test_setup
GIT_SETUP_LOG_FILE="${TEST_TEMP_DIR}/test.log"
_gs_log "INFO" ""
assert_file_exists "${GIT_SETUP_LOG_FILE}" "Should create log file even with empty message"
assert_contains "$(cat "${GIT_SETUP_LOG_FILE}")" "[INFO]" "Should log the level"
test_teardown

test_case "_gs_log silently fails when log file is not writable"
test_setup
# Try to write to a non-existent directory
GIT_SETUP_LOG_FILE="/nonexistent/path/test.log"
# This should not error, just silently fail
_gs_log "INFO" "This should not cause an error"
result=$?
assert_equals 0 "${result}" "Should return success even when log fails"
test_teardown

test_case "_gs_log uses /dev/null when GIT_SETUP_LOG_FILE is unset"
test_setup
unset GIT_SETUP_LOG_FILE
# This should not error, logs go to /dev/null
_gs_log "INFO" "Message to /dev/null"
result=$?
assert_equals 0 "${result}" "Should succeed when logging to /dev/null"
test_teardown

test_case "_gs_log handles special characters in message"
test_setup
GIT_SETUP_LOG_FILE="${TEST_TEMP_DIR}/test.log"
_gs_log "INFO" "Message with \$special & 'chars' \"quoted\""
log_content=$(cat "${GIT_SETUP_LOG_FILE}")
assert_contains "${log_content}" "special" "Should log special characters"
test_teardown

test_case "_gs_log handles very long messages"
test_setup
GIT_SETUP_LOG_FILE="${TEST_TEMP_DIR}/test.log"
long_message="the quick brown fox jumped over the lazy brown dog what am i typing here this is way too long"
_gs_log "INFO" "${long_message}"
log_content=$(cat "${GIT_SETUP_LOG_FILE}")
assert_contains "${log_content}" "the quick brown fox" "Should log long messages"
assert_contains "${log_content}" "this is way too long" "Should log entire message"
test_teardown

# ============================================================
# Test Suite: _gs_log_info
# ============================================================

test_suite "_gs_log_info"

test_case "_gs_log_info logs with INFO level"
test_setup
GIT_SETUP_LOG_FILE="${TEST_TEMP_DIR}/test.log"
_gs_log_info "Info message"
log_content=$(cat "${GIT_SETUP_LOG_FILE}")
assert_contains "${log_content}" "[INFO]" "Should log with INFO level"
assert_contains "${log_content}" "Info message" "Should log the message"
test_teardown

test_case "_gs_log_info handles multiple arguments"
test_setup
GIT_SETUP_LOG_FILE="${TEST_TEMP_DIR}/test.log"
_gs_log_info "Processing" "item" "123"
log_content=$(cat "${GIT_SETUP_LOG_FILE}")
assert_contains "${log_content}" "Processing item 123" "Should combine arguments"
test_teardown

test_case "_gs_log_info works without arguments"
test_setup
GIT_SETUP_LOG_FILE="${TEST_TEMP_DIR}/test.log"
_gs_log_info
log_content=$(cat "${GIT_SETUP_LOG_FILE}")
assert_contains "${log_content}" "[INFO]" "Should log INFO level even without message"
test_teardown

# ============================================================
# Test Suite: _gs_log_warn
# ============================================================

test_suite "_gs_log_warn"

test_case "_gs_log_warn logs with WARN level"
test_setup
GIT_SETUP_LOG_FILE="${TEST_TEMP_DIR}/test.log"
_gs_log_warn "Warning message"
log_content=$(cat "${GIT_SETUP_LOG_FILE}")
assert_contains "${log_content}" "[WARN]" "Should log with WARN level"
assert_contains "${log_content}" "Warning message" "Should log the message"
test_teardown

test_case "_gs_log_warn handles multiple arguments"
test_setup
GIT_SETUP_LOG_FILE="${TEST_TEMP_DIR}/test.log"
_gs_log_warn "Deprecated" "feature" "detected"
log_content=$(cat "${GIT_SETUP_LOG_FILE}")
assert_contains "${log_content}" "Deprecated feature detected" "Should combine arguments"
test_teardown

test_case "_gs_log_warn distinguishes from other levels"
test_setup
GIT_SETUP_LOG_FILE="${TEST_TEMP_DIR}/test.log"
_gs_log_info "Info message"
_gs_log_warn "Warn message"
log_content=$(cat "${GIT_SETUP_LOG_FILE}")
# Check that both levels exist and are different
assert_contains "${log_content}" "[INFO]" "Should have INFO level"
assert_contains "${log_content}" "[WARN]" "Should have WARN level"
test_teardown

# ============================================================
# Test Suite: _gs_log_error
# ============================================================

test_suite "_gs_log_error"

test_case "_gs_log_error logs with ERROR level"
test_setup
GIT_SETUP_LOG_FILE="${TEST_TEMP_DIR}/test.log"
_gs_log_error "Error message"
log_content=$(cat "${GIT_SETUP_LOG_FILE}")
assert_contains "${log_content}" "[ERROR]" "Should log with ERROR level"
assert_contains "${log_content}" "Error message" "Should log the message"
test_teardown

test_case "_gs_log_error handles multiple arguments"
test_setup
GIT_SETUP_LOG_FILE="${TEST_TEMP_DIR}/test.log"
_gs_log_error "Failed to" "process" "file"
log_content=$(cat "${GIT_SETUP_LOG_FILE}")
assert_contains "${log_content}" "Failed to process file" "Should combine arguments"
test_teardown

test_case "_gs_log_error works for critical failures"
test_setup
GIT_SETUP_LOG_FILE="${TEST_TEMP_DIR}/test.log"
_gs_log_error "Critical: System failure detected"
log_content=$(cat "${GIT_SETUP_LOG_FILE}")
assert_contains "${log_content}" "Critical" "Should log critical errors"
test_teardown

# ============================================================
# Test Suite: Integration Tests
# ============================================================

test_suite "Integration Tests"

test_case "All log levels work together"
test_setup
GIT_SETUP_LOG_FILE="${TEST_TEMP_DIR}/test.log"
_gs_log_info "Starting operation"
_gs_log_warn "Minor issue detected"
_gs_log_info "Continuing anyway"
_gs_log_error "Operation failed"

log_content=$(cat "${GIT_SETUP_LOG_FILE}")
line_count=$(wc -l <"${GIT_SETUP_LOG_FILE}")

assert_true "[ ${line_count} -eq 4 ]" "Should have 4 log entries"
assert_contains "${log_content}" "[INFO]" "Should have INFO entries"
assert_contains "${log_content}" "[WARN]" "Should have WARN entry"
assert_contains "${log_content}" "[ERROR]" "Should have ERROR entry"
test_teardown

test_case "Log file grows correctly over time"
test_setup
GIT_SETUP_LOG_FILE="${TEST_TEMP_DIR}/test.log"

# Log 10 messages
i=1
while [ $i -le 10 ]; do
	_gs_log_info "Message ${i}"
	i=$((i + 1))
done

line_count=$(wc -l <"${GIT_SETUP_LOG_FILE}")
assert_true "[ ${line_count} -eq 10 ]" "Should have 10 log entries"

# Check first and last messages
log_content=$(cat "${GIT_SETUP_LOG_FILE}")
assert_contains "${log_content}" "Message 1" "Should contain first message"
assert_contains "${log_content}" "Message 10" "Should contain last message"
test_teardown

test_case "Logs maintain chronological order"
test_setup
GIT_SETUP_LOG_FILE="${TEST_TEMP_DIR}/test.log"
_gs_log_info "First"
sleep 1
_gs_log_info "Second"
sleep 1
_gs_log_info "Third"

# Get line numbers for each message
first_line=$(grep -n "First" "${GIT_SETUP_LOG_FILE}" | cut -d: -f1)
second_line=$(grep -n "Second" "${GIT_SETUP_LOG_FILE}" | cut -d: -f1)
third_line=$(grep -n "Third" "${GIT_SETUP_LOG_FILE}" | cut -d: -f1)

assert_true "[ ${first_line} -lt ${second_line} ]" "First should come before Second"
assert_true "[ ${second_line} -lt ${third_line} ]" "Second should come before Third"
test_teardown

test_case "Log file can be rotated/cleared"
test_setup
GIT_SETUP_LOG_FILE="${TEST_TEMP_DIR}/test.log"
_gs_log_info "Before rotation"
line_count_before=$(wc -l <"${GIT_SETUP_LOG_FILE}")

# Rotate (simulate by clearing file)
: >"${GIT_SETUP_LOG_FILE}"

_gs_log_info "After rotation"
line_count_after=$(wc -l <"${GIT_SETUP_LOG_FILE}")

assert_true "[ ${line_count_before} -eq 1 ]" "Should have 1 entry before rotation"
assert_true "[ ${line_count_after} -eq 1 ]" "Should have 1 entry after rotation"
assert_contains "$(cat "${GIT_SETUP_LOG_FILE}")" "After rotation" "Should only have new message"
test_teardown

test_case "Concurrent logging to same file"
test_setup
GIT_SETUP_LOG_FILE="${TEST_TEMP_DIR}/test.log"

# Simulate concurrent writes (background processes)
_gs_log_info "Process 1 message 1" &
_gs_log_info "Process 2 message 1" &
_gs_log_info "Process 1 message 2" &
_gs_log_info "Process 2 message 2" &
wait

line_count=$(wc -l <"${GIT_SETUP_LOG_FILE}")
assert_true "[ ${line_count} -eq 4 ]" "Should have all 4 concurrent log entries"
test_teardown

test_case "Error handling: permission denied on log file"
test_setup
GIT_SETUP_LOG_FILE="${TEST_TEMP_DIR}/test.log"
touch "${GIT_SETUP_LOG_FILE}"
chmod 000 "${GIT_SETUP_LOG_FILE}"

# Should not error out, just fail silently
_gs_log_info "This should fail silently"
result=$?

chmod 644 "${GIT_SETUP_LOG_FILE}" # Restore for cleanup
assert_equals 0 "${result}" "Should return success even when write fails"
test_teardown

test_case "Log file in nested directory"
test_setup
nested_dir="${TEST_TEMP_DIR}/logs/nested/deep"
mkdir -p "${nested_dir}"
GIT_SETUP_LOG_FILE="${nested_dir}/test.log"

_gs_log_info "Message in nested directory"
assert_file_exists "${GIT_SETUP_LOG_FILE}" "Should create log in nested directory"
assert_contains "$(cat "${GIT_SETUP_LOG_FILE}")" "Message in nested directory" "Should log message"
test_teardown

# ============================================================
# Run all tests and report results
# ============================================================

test_summary
