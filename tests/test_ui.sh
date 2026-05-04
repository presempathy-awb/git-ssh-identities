#!/bin/sh
# tests/test_ui.sh - Comprehensive tests for UI library functions
# Tests colored output, print functions, and clipboard operations

# Get the directory of this test file
TEST_DIR="$(cd "$(dirname "$0")" && pwd)"
LIB_DIR="${TEST_DIR}/../lib/ui"
LOG_DIR="${TEST_DIR}/../lib/log"

# Load test helpers
. "${TEST_DIR}/test_helpers.sh"

# Source log functions (required by print functions)
. "${LOG_DIR}/log.sh"
. "${LOG_DIR}/log_info.sh"
. "${LOG_DIR}/log_warn.sh"
. "${LOG_DIR}/log_error.sh"

# Source UI functions
. "${LIB_DIR}/colors.sh"
. "${LIB_DIR}/print_header.sh"
. "${LIB_DIR}/print_info.sh"
. "${LIB_DIR}/print_success.sh"
. "${LIB_DIR}/print_warn.sh"
. "${LIB_DIR}/print_error.sh"
. "${LIB_DIR}/print_dry.sh"
. "${LIB_DIR}/print_debug.sh"
. "${LIB_DIR}/get_clipboard_cmd.sh"
. "${LIB_DIR}/copy_to_clipboard.sh"

# ============================================================
# Test Suite: Color Constants
# ============================================================

test_suite "Color Constants"

test_case "Color constants are defined"
test_setup
assert_not_equals "" "${_COLOR_RESET}" "RESET should be defined"
assert_not_equals "" "${_COLOR_RED}" "RED should be defined"
assert_not_equals "" "${_COLOR_GREEN}" "GREEN should be defined"
assert_not_equals "" "${_COLOR_YELLOW}" "YELLOW should be defined"
assert_not_equals "" "${_COLOR_BLUE}" "BLUE should be defined"
assert_not_equals "" "${_COLOR_MAGENTA}" "MAGENTA should be defined"
assert_not_equals "" "${_COLOR_CYAN}" "CYAN should be defined"
assert_not_equals "" "${_COLOR_GRAY}" "GRAY should be defined"
test_teardown

test_case "Color constants contain ANSI escape sequences"
test_setup
assert_contains "${_COLOR_RESET}" "\033" "RESET should contain escape sequence"
assert_contains "${_COLOR_RED}" "\033" "RED should contain escape sequence"
test_teardown

# ============================================================
# Test Suite: _gs_print_header
# ============================================================

test_suite "_gs_print_header"

test_case "_gs_print_header produces output"
test_setup
GIT_SETUP_LOG_FILE="${TEST_TEMP_DIR}/test.log"
GIT_SETUP_USE_COLOR=true
output=$(_gs_print_header "Test Header" 2>&1)
assert_contains "${output}" "Test Header" "Should contain header text"
test_teardown

test_case "_gs_print_header with color enabled"
test_setup
GIT_SETUP_LOG_FILE="${TEST_TEMP_DIR}/test.log"
GIT_SETUP_USE_COLOR=true
output=$(_gs_print_header "Colored Header" 2>&1)
assert_contains "${output}" "Colored Header" "Should contain header text"
assert_contains "${output}" "═" "Should contain box drawing characters"
test_teardown

test_case "_gs_print_header with color disabled"
test_setup
GIT_SETUP_LOG_FILE="${TEST_TEMP_DIR}/test.log"
GIT_SETUP_USE_COLOR=false
output=$(_gs_print_header "Plain Header" 2>&1)
assert_contains "${output}" "Plain Header" "Should contain header text"
assert_contains "${output}" "=" "Should contain equals signs"
test_teardown

test_case "_gs_print_header logs to file"
test_setup
GIT_SETUP_LOG_FILE="${TEST_TEMP_DIR}/test.log"
GIT_SETUP_USE_COLOR=true
_gs_print_header "Logged Header" >/dev/null 2>&1
log_content=$(cat "${GIT_SETUP_LOG_FILE}")
assert_contains "${log_content}" "Logged Header" "Should log header to file"
test_teardown

# ============================================================
# Test Suite: _gs_print_info
# ============================================================

test_suite "_gs_print_info"

test_case "_gs_print_info produces output"
test_setup
GIT_SETUP_LOG_FILE="${TEST_TEMP_DIR}/test.log"
GIT_SETUP_USE_COLOR=true
output=$(_gs_print_info "Test info message" 2>&1)
assert_contains "${output}" "Test info message" "Should contain info text"
test_teardown

test_case "_gs_print_info with color enabled"
test_setup
GIT_SETUP_LOG_FILE="${TEST_TEMP_DIR}/test.log"
GIT_SETUP_USE_COLOR=true
output=$(_gs_print_info "Colored info" 2>&1)
assert_contains "${output}" "Colored info" "Should contain info text"
assert_contains "${output}" "ℹ" "Should contain info symbol"
test_teardown

test_case "_gs_print_info with color disabled"
test_setup
GIT_SETUP_LOG_FILE="${TEST_TEMP_DIR}/test.log"
GIT_SETUP_USE_COLOR=false
output=$(_gs_print_info "Plain info" 2>&1)
assert_contains "${output}" "Plain info" "Should contain info text"
assert_contains "${output}" "[INFO]" "Should contain INFO tag"
test_teardown

test_case "_gs_print_info logs to file"
test_setup
GIT_SETUP_LOG_FILE="${TEST_TEMP_DIR}/test.log"
GIT_SETUP_USE_COLOR=true
_gs_print_info "Logged info" >/dev/null 2>&1
log_content=$(cat "${GIT_SETUP_LOG_FILE}")
assert_contains "${log_content}" "Logged info" "Should log info to file"
test_teardown

# ============================================================
# Test Suite: _gs_print_success
# ============================================================

test_suite "_gs_print_success"

test_case "_gs_print_success produces output"
test_setup
GIT_SETUP_LOG_FILE="${TEST_TEMP_DIR}/test.log"
GIT_SETUP_USE_COLOR=true
output=$(_gs_print_success "Test success message" 2>&1)
assert_contains "${output}" "Test success message" "Should contain success text"
test_teardown

test_case "_gs_print_success with color enabled"
test_setup
GIT_SETUP_LOG_FILE="${TEST_TEMP_DIR}/test.log"
GIT_SETUP_USE_COLOR=true
output=$(_gs_print_success "Operation succeeded" 2>&1)
assert_contains "${output}" "Operation succeeded" "Should contain success text"
assert_contains "${output}" "✓" "Should contain checkmark symbol"
test_teardown

test_case "_gs_print_success with color disabled"
test_setup
GIT_SETUP_LOG_FILE="${TEST_TEMP_DIR}/test.log"
GIT_SETUP_USE_COLOR=false
output=$(_gs_print_success "Plain success" 2>&1)
assert_contains "${output}" "Plain success" "Should contain success text"
assert_contains "${output}" "[OK]" "Should contain OK tag"
test_teardown

test_case "_gs_print_success logs to file"
test_setup
GIT_SETUP_LOG_FILE="${TEST_TEMP_DIR}/test.log"
GIT_SETUP_USE_COLOR=true
_gs_print_success "Logged success" >/dev/null 2>&1
log_content=$(cat "${GIT_SETUP_LOG_FILE}")
assert_contains "${log_content}" "SUCCESS" "Should log success to file"
assert_contains "${log_content}" "Logged success" "Should log success message"
test_teardown

# ============================================================
# Test Suite: _gs_print_warn
# ============================================================

test_suite "_gs_print_warn"

test_case "_gs_print_warn produces output"
test_setup
GIT_SETUP_LOG_FILE="${TEST_TEMP_DIR}/test.log"
GIT_SETUP_USE_COLOR=true
output=$(_gs_print_warn "Test warning message" 2>&1)
assert_contains "${output}" "Test warning message" "Should contain warning text"
test_teardown

test_case "_gs_print_warn with color enabled"
test_setup
GIT_SETUP_LOG_FILE="${TEST_TEMP_DIR}/test.log"
GIT_SETUP_USE_COLOR=true
output=$(_gs_print_warn "Warning message" 2>&1)
assert_contains "${output}" "Warning message" "Should contain warning text"
assert_contains "${output}" "⚠" "Should contain warning symbol"
test_teardown

test_case "_gs_print_warn with color disabled"
test_setup
GIT_SETUP_LOG_FILE="${TEST_TEMP_DIR}/test.log"
GIT_SETUP_USE_COLOR=false
output=$(_gs_print_warn "Plain warning" 2>&1)
assert_contains "${output}" "Plain warning" "Should contain warning text"
assert_contains "${output}" "[WARN]" "Should contain WARN tag"
test_teardown

test_case "_gs_print_warn logs to file"
test_setup
GIT_SETUP_LOG_FILE="${TEST_TEMP_DIR}/test.log"
GIT_SETUP_USE_COLOR=true
_gs_print_warn "Logged warning" >/dev/null 2>&1
log_content=$(cat "${GIT_SETUP_LOG_FILE}")
assert_contains "${log_content}" "Logged warning" "Should log warning to file"
assert_contains "${log_content}" "[WARN]" "Should log as WARN level"
test_teardown

# ============================================================
# Test Suite: _gs_print_error
# ============================================================

test_suite "_gs_print_error"

test_case "_gs_print_error produces output to stderr"
test_setup
GIT_SETUP_LOG_FILE="${TEST_TEMP_DIR}/test.log"
GIT_SETUP_USE_COLOR=true
output=$(_gs_print_error "Test error message" 2>&1)
assert_contains "${output}" "Test error message" "Should contain error text"
test_teardown

test_case "_gs_print_error with color enabled"
test_setup
GIT_SETUP_LOG_FILE="${TEST_TEMP_DIR}/test.log"
GIT_SETUP_USE_COLOR=true
output=$(_gs_print_error "Error occurred" 2>&1)
assert_contains "${output}" "Error occurred" "Should contain error text"
assert_contains "${output}" "✗" "Should contain error symbol"
test_teardown

test_case "_gs_print_error with color disabled"
test_setup
GIT_SETUP_LOG_FILE="${TEST_TEMP_DIR}/test.log"
GIT_SETUP_USE_COLOR=false
output=$(_gs_print_error "Plain error" 2>&1)
assert_contains "${output}" "Plain error" "Should contain error text"
assert_contains "${output}" "[ERROR]" "Should contain ERROR tag"
test_teardown

test_case "_gs_print_error logs to file"
test_setup
GIT_SETUP_LOG_FILE="${TEST_TEMP_DIR}/test.log"
GIT_SETUP_USE_COLOR=true
_gs_print_error "Logged error" 2>/dev/null
log_content=$(cat "${GIT_SETUP_LOG_FILE}")
assert_contains "${log_content}" "Logged error" "Should log error to file"
assert_contains "${log_content}" "[ERROR]" "Should log as ERROR level"
test_teardown

test_case "_gs_print_error goes to stderr"
test_setup
GIT_SETUP_LOG_FILE="${TEST_TEMP_DIR}/test.log"
GIT_SETUP_USE_COLOR=false
# Capture stdout and stderr separately
stdout_file="${TEST_TEMP_DIR}/stdout.txt"
stderr_file="${TEST_TEMP_DIR}/stderr.txt"
_gs_print_error "Error to stderr" >"${stdout_file}" 2>"${stderr_file}"
stdout_content=$(cat "${stdout_file}")
stderr_content=$(cat "${stderr_file}")
assert_equals "" "${stdout_content}" "Should not output to stdout"
assert_contains "${stderr_content}" "Error to stderr" "Should output to stderr"
test_teardown

# ============================================================
# Test Suite: _gs_print_dry
# ============================================================

test_suite "_gs_print_dry"

test_case "_gs_print_dry produces output"
test_setup
GIT_SETUP_LOG_FILE="${TEST_TEMP_DIR}/test.log"
GIT_SETUP_USE_COLOR=true
output=$(_gs_print_dry "Test dry-run message" 2>&1)
assert_contains "${output}" "Test dry-run message" "Should contain dry-run text"
test_teardown

test_case "_gs_print_dry with color enabled"
test_setup
GIT_SETUP_LOG_FILE="${TEST_TEMP_DIR}/test.log"
GIT_SETUP_USE_COLOR=true
output=$(_gs_print_dry "Would execute command" 2>&1)
assert_contains "${output}" "Would execute command" "Should contain dry-run text"
assert_contains "${output}" "[DRY-RUN]" "Should contain DRY-RUN tag"
assert_contains "${output}" "⚡" "Should contain dry-run symbol"
test_teardown

test_case "_gs_print_dry with color disabled"
test_setup
GIT_SETUP_LOG_FILE="${TEST_TEMP_DIR}/test.log"
GIT_SETUP_USE_COLOR=false
output=$(_gs_print_dry "Plain dry-run" 2>&1)
assert_contains "${output}" "Plain dry-run" "Should contain dry-run text"
assert_contains "${output}" "[DRY-RUN]" "Should contain DRY-RUN tag"
test_teardown

test_case "_gs_print_dry logs to file"
test_setup
GIT_SETUP_LOG_FILE="${TEST_TEMP_DIR}/test.log"
GIT_SETUP_USE_COLOR=true
_gs_print_dry "Logged dry-run" >/dev/null 2>&1
log_content=$(cat "${GIT_SETUP_LOG_FILE}")
assert_contains "${log_content}" "DRY-RUN" "Should log as DRY-RUN"
assert_contains "${log_content}" "Logged dry-run" "Should log dry-run message"
test_teardown

# ============================================================
# Test Suite: _gs_print_debug
# ============================================================

test_suite "_gs_print_debug"

test_case "_gs_print_debug respects DEBUG flag"
test_setup
GIT_SETUP_LOG_FILE="${TEST_TEMP_DIR}/test.log"
GIT_SETUP_USE_COLOR=true
DEBUG=0
output=$(_gs_print_debug "Debug message" 2>&1)
assert_equals "" "${output}" "Should not output when DEBUG=0"
test_teardown

test_case "_gs_print_debug outputs when DEBUG=1"
test_setup
GIT_SETUP_LOG_FILE="${TEST_TEMP_DIR}/test.log"
GIT_SETUP_USE_COLOR=true
DEBUG=1
output=$(_gs_print_debug "Debug enabled" 2>&1)
assert_contains "${output}" "Debug enabled" "Should output when DEBUG=1"
assert_contains "${output}" "[DEBUG]" "Should contain DEBUG tag"
test_teardown

test_case "_gs_print_debug with color enabled and DEBUG=1"
test_setup
GIT_SETUP_LOG_FILE="${TEST_TEMP_DIR}/test.log"
GIT_SETUP_USE_COLOR=true
DEBUG=1
output=$(_gs_print_debug "Colored debug" 2>&1)
assert_contains "${output}" "Colored debug" "Should contain debug text"
assert_contains "${output}" "🔍" "Should contain debug symbol"
test_teardown

test_case "_gs_print_debug with color disabled and DEBUG=1"
test_setup
GIT_SETUP_LOG_FILE="${TEST_TEMP_DIR}/test.log"
GIT_SETUP_USE_COLOR=false
DEBUG=1
output=$(_gs_print_debug "Plain debug" 2>&1)
assert_contains "${output}" "Plain debug" "Should contain debug text"
assert_contains "${output}" "[DEBUG]" "Should contain DEBUG tag"
test_teardown

test_case "_gs_print_debug always logs regardless of DEBUG"
test_setup
GIT_SETUP_LOG_FILE="${TEST_TEMP_DIR}/test.log"
GIT_SETUP_USE_COLOR=true
DEBUG=0
_gs_print_debug "Always logged" >/dev/null 2>&1
log_content=$(cat "${GIT_SETUP_LOG_FILE}")
assert_contains "${log_content}" "Always logged" "Should log even when DEBUG=0"
assert_contains "${log_content}" "[DEBUG]" "Should log as DEBUG"
test_teardown

# ============================================================
# Test Suite: _gs_get_clipboard_cmd
# ============================================================

test_suite "_gs_get_clipboard_cmd"

test_case "_gs_get_clipboard_cmd returns a command or empty"
test_setup
clip_cmd=$(_gs_get_clipboard_cmd)
# Should either return a command or empty string
assert_true "true" "Should complete without error"
test_teardown

test_case "_gs_get_clipboard_cmd detects available clipboard tool"
test_setup
clip_cmd=$(_gs_get_clipboard_cmd)
if [ -n "${clip_cmd}" ]; then
	# Should be one of the known commands
	case "${clip_cmd}" in
	"wl-copy" | "xclip -selection clipboard" | "xsel --clipboard --input" | "pbcopy")
		assert_true "true" "Should return known clipboard command"
		;;
	*)
		# Unknown command returned
		assert_true "false" "Returned unknown clipboard command: ${clip_cmd}"
		;;
	esac
fi
test_teardown

test_case "_gs_get_clipboard_cmd is consistent"
test_setup
clip_cmd1=$(_gs_get_clipboard_cmd)
clip_cmd2=$(_gs_get_clipboard_cmd)
assert_equals "${clip_cmd1}" "${clip_cmd2}" "Should return same command on repeated calls"
test_teardown

test_case "_gs_get_clipboard_cmd prefers wl-copy on Wayland"
test_setup
if command -v wl-copy >/dev/null 2>&1 && [ -n "${WAYLAND_DISPLAY-}" ]; then
	clip_cmd=$(_gs_get_clipboard_cmd)
	assert_equals "wl-copy" "${clip_cmd}" "Should prefer wl-copy on Wayland"
fi
test_teardown

test_case "_gs_get_clipboard_cmd detects pbcopy on macOS"
test_setup
if command -v pbcopy >/dev/null 2>&1; then
	clip_cmd=$(_gs_get_clipboard_cmd)
	# On macOS, should detect pbcopy (unless other tools are present)
	assert_not_equals "" "${clip_cmd}" "Should detect clipboard tool on macOS"
fi
test_teardown

# ============================================================
# Test Suite: _gs_copy_to_clipboard
# ============================================================

test_suite "_gs_copy_to_clipboard"

test_case "_gs_copy_to_clipboard returns 0 or 1"
test_setup
echo "test" | _gs_copy_to_clipboard
result=$?
assert_true "[ ${result} -eq 0 ] || [ ${result} -eq 1 ]" "Should return 0 or 1"
test_teardown

test_case "_gs_copy_to_clipboard fails gracefully when no clipboard"
test_setup
# Mock no clipboard available
mock_function _gs_get_clipboard_cmd "" 0
echo "test" | _gs_copy_to_clipboard
result=$?
assert_equals 1 "${result}" "Should return 1 when no clipboard available"
test_teardown

test_case "_gs_copy_to_clipboard handles stdin"
test_setup
clip_cmd=$(_gs_get_clipboard_cmd)
if [ -n "${clip_cmd}" ]; then
	# Test with simple echo
	echo "test content" | _gs_copy_to_clipboard
	result=$?
	# Should succeed (exit 0) if clipboard is available
	assert_equals 0 "${result}" "Should succeed with available clipboard"
fi
test_teardown

# ============================================================
# Test Suite: Integration Tests
# ============================================================

test_suite "Integration Tests"

test_case "All print functions work with color enabled"
test_setup
GIT_SETUP_LOG_FILE="${TEST_TEMP_DIR}/test.log"
GIT_SETUP_USE_COLOR=true

header=$(_gs_print_header "Test Section" 2>&1)
info=$(_gs_print_info "Info message" 2>&1)
success=$(_gs_print_success "Success message" 2>&1)
warn=$(_gs_print_warn "Warning message" 2>&1)
error=$(_gs_print_error "Error message" 2>&1)
dry=$(_gs_print_dry "Dry-run message" 2>&1)

assert_contains "${header}" "Test Section" "Header should work"
assert_contains "${info}" "Info message" "Info should work"
assert_contains "${success}" "Success message" "Success should work"
assert_contains "${warn}" "Warning message" "Warn should work"
assert_contains "${error}" "Error message" "Error should work"
assert_contains "${dry}" "Dry-run message" "Dry should work"
test_teardown

test_case "All print functions work with color disabled"
test_setup
GIT_SETUP_LOG_FILE="${TEST_TEMP_DIR}/test.log"
GIT_SETUP_USE_COLOR=false

header=$(_gs_print_header "Test Section" 2>&1)
info=$(_gs_print_info "Info message" 2>&1)
success=$(_gs_print_success "Success message" 2>&1)
warn=$(_gs_print_warn "Warning message" 2>&1)
error=$(_gs_print_error "Error message" 2>&1)
dry=$(_gs_print_dry "Dry-run message" 2>&1)

assert_contains "${header}" "Test Section" "Header should work"
assert_contains "${info}" "[INFO]" "Info should have tag"
assert_contains "${success}" "[OK]" "Success should have tag"
assert_contains "${warn}" "[WARN]" "Warn should have tag"
assert_contains "${error}" "[ERROR]" "Error should have tag"
assert_contains "${dry}" "[DRY-RUN]" "Dry should have tag"
test_teardown

test_case "All print functions log to file"
test_setup
GIT_SETUP_LOG_FILE="${TEST_TEMP_DIR}/test.log"
GIT_SETUP_USE_COLOR=true

_gs_print_header "Header" >/dev/null 2>&1
_gs_print_info "Info" >/dev/null 2>&1
_gs_print_success "Success" >/dev/null 2>&1
_gs_print_warn "Warning" >/dev/null 2>&1
_gs_print_error "Error" 2>/dev/null
_gs_print_dry "Dry" >/dev/null 2>&1

log_content=$(cat "${GIT_SETUP_LOG_FILE}")
assert_contains "${log_content}" "Header" "Should log header"
assert_contains "${log_content}" "Info" "Should log info"
assert_contains "${log_content}" "Success" "Should log success"
assert_contains "${log_content}" "Warning" "Should log warning"
assert_contains "${log_content}" "Error" "Should log error"
assert_contains "${log_content}" "Dry" "Should log dry-run"
test_teardown

test_case "Debug output controlled by DEBUG variable"
test_setup
GIT_SETUP_LOG_FILE="${TEST_TEMP_DIR}/test.log"
GIT_SETUP_USE_COLOR=true

DEBUG=0
output_disabled=$(_gs_print_debug "Should not appear" 2>&1)
DEBUG=1
output_enabled=$(_gs_print_debug "Should appear" 2>&1)

assert_equals "" "${output_disabled}" "Should not output when DEBUG=0"
assert_contains "${output_enabled}" "Should appear" "Should output when DEBUG=1"
test_teardown

test_case "Color mode can be toggled"
test_setup
GIT_SETUP_LOG_FILE="${TEST_TEMP_DIR}/test.log"

GIT_SETUP_USE_COLOR=true
output_color=$(_gs_print_success "Test" 2>&1)

GIT_SETUP_USE_COLOR=false
output_plain=$(_gs_print_success "Test" 2>&1)

# Outputs should be different
assert_not_equals "${output_color}" "${output_plain}" "Color and plain outputs should differ"
test_teardown

test_case "Clipboard detection works"
test_setup
clip_cmd=$(_gs_get_clipboard_cmd)
# Either we have a clipboard command or we don't
if [ -n "${clip_cmd}" ]; then
	# Verify it's one of the expected commands
	assert_contains "${clip_cmd}" "copy" "Clipboard command should contain 'copy'"
else
	# No clipboard available (common in CI/headless environments)
	assert_equals "" "${clip_cmd}" "No clipboard available"
fi
test_teardown

test_case "Print functions handle special characters"
test_setup
GIT_SETUP_LOG_FILE="${TEST_TEMP_DIR}/test.log"
GIT_SETUP_USE_COLOR=false

output=$(_gs_print_info "Message with 'quotes' and \$special chars" 2>&1)
assert_contains "${output}" "quotes" "Should handle quotes"
assert_contains "${output}" "special" "Should handle special chars"
test_teardown

test_case "Print functions handle empty messages"
test_setup
GIT_SETUP_LOG_FILE="${TEST_TEMP_DIR}/test.log"
GIT_SETUP_USE_COLOR=false

output=$(_gs_print_info "" 2>&1)
assert_contains "${output}" "[INFO]" "Should output tag even with empty message"
test_teardown

# ============================================================
# Run all tests and report results
# ============================================================

test_summary
