#!/bin/sh
# Test helper functions for git-setup test suite
# Provides assertion functions, test setup/teardown, and utilities

# Test counters
TEST_COUNT=0
TEST_PASSED=0
TEST_FAILED=0
TEST_SKIPPED=0

# Test state
CURRENT_TEST=""
CURRENT_SUITE=""

# Colors for output
if [ -t 1 ] && [ "${TERM:-dumb}" != "dumb" ]; then
	TEST_USE_COLOR=true
	TEST_COLOR_GREEN='\033[0;32m'
	TEST_COLOR_RED='\033[0;31m'
	TEST_COLOR_YELLOW='\033[0;33m'
	TEST_COLOR_BLUE='\033[0;34m'
	TEST_COLOR_GRAY='\033[0;90m'
	TEST_COLOR_RESET='\033[0m'
else
	TEST_USE_COLOR=false
	TEST_COLOR_GREEN=''
	TEST_COLOR_RED=''
	TEST_COLOR_YELLOW=''
	TEST_COLOR_BLUE=''
	TEST_COLOR_GRAY=''
	TEST_COLOR_RESET=''
fi

# Temporary files for test isolation
TEST_TEMP_DIR=""
TEST_TEMP_FILES=""

# ============================================================================
# Test Suite Management
# ============================================================================

test_suite() {
	CURRENT_SUITE="$1"
	if [ "${TEST_USE_COLOR}" = "true" ]; then
		printf "\n${TEST_COLOR_BLUE}━━━ Test Suite: %s ━━━${TEST_COLOR_RESET}\n" "${CURRENT_SUITE}"
	else
		printf "\n=== Test Suite: %s ===\n" "${CURRENT_SUITE}"
	fi
}

test_case() {
	CURRENT_TEST="$1"
	TEST_COUNT=$((TEST_COUNT + 1))
}

# ============================================================================
# Assertion Functions
# ============================================================================

assert_equals() {
	_expected="$1"
	_actual="$2"
	_message="${3:-Values should be equal}"

	if [ "${_expected}" = "${_actual}" ]; then
		test_pass "${_message}"
		return 0
	else
		test_fail "${_message}" "Expected: '${_expected}', Got: '${_actual}'"
		return 1
	fi
}

assert_not_equals() {
	_expected="$1"
	_actual="$2"
	_message="${3:-Values should not be equal}"

	if [ "${_expected}" != "${_actual}" ]; then
		test_pass "${_message}"
		return 0
	else
		test_fail "${_message}" "Both values are: '${_expected}'"
		return 1
	fi
}

assert_true() {
	_condition="$1"
	_message="${2:-Condition should be true}"

	# If condition is literally "true" or "0", pass
	if [ "${_condition}" = "true" ] || [ "${_condition}" = "0" ]; then
		test_pass "${_message}"
		return 0
	# Otherwise, evaluate the condition as a shell command/expression
	elif eval "${_condition}" 2>/dev/null; then
		test_pass "${_message}"
		return 0
	else
		test_fail "${_message}" "Condition was: '${_condition}'"
		return 1
	fi
}

assert_false() {
	_condition="$1"
	_message="${2:-Condition should be false}"

	if [ "${_condition}" = "false" ] || [ "${_condition}" != "0" ] && [ "${_condition}" != "true" ]; then
		test_pass "${_message}"
		return 0
	else
		test_fail "${_message}" "Condition was: '${_condition}'"
		return 1
	fi
}

assert_success() {
	_command="$1"
	_message="${2:-Command should succeed}"

	if eval "${_command}" >/dev/null 2>&1; then
		test_pass "${_message}"
		return 0
	else
		test_fail "${_message}" "Command failed: ${_command}"
		return 1
	fi
}

assert_failure() {
	_command="$1"
	_message="${2:-Command should fail}"

	if ! eval "${_command}" >/dev/null 2>&1; then
		test_pass "${_message}"
		return 0
	else
		test_fail "${_message}" "Command succeeded: ${_command}"
		return 1
	fi
}

assert_contains() {
	_haystack="$1"
	_needle="$2"
	_message="${3:-String should contain substring}"

	case "${_haystack}" in
	*"${_needle}"*)
		test_pass "${_message}"
		return 0
		;;
	*)
		test_fail "${_message}" "String '${_haystack}' does not contain '${_needle}'"
		return 1
		;;
	esac
}

assert_not_contains() {
	_haystack="$1"
	_needle="$2"
	_message="${3:-String should not contain substring}"

	case "${_haystack}" in
	*"${_needle}"*)
		test_fail "${_message}" "String '${_haystack}' contains '${_needle}'"
		return 1
		;;
	*)
		test_pass "${_message}"
		return 0
		;;
	esac
}

assert_file_exists() {
	_file="$1"
	_message="${2:-File should exist}"

	if [ -f "${_file}" ]; then
		test_pass "${_message}"
		return 0
	else
		test_fail "${_message}" "File does not exist: ${_file}"
		return 1
	fi
}

assert_file_not_exists() {
	_file="$1"
	_message="${2:-File should not exist}"

	if [ ! -f "${_file}" ]; then
		test_pass "${_message}"
		return 0
	else
		test_fail "${_message}" "File exists: ${_file}"
		return 1
	fi
}

assert_dir_exists() {
	_dir="$1"
	_message="${2:-Directory should exist}"

	if [ -d "${_dir}" ]; then
		test_pass "${_message}"
		return 0
	else
		test_fail "${_message}" "Directory does not exist: ${_dir}"
		return 1
	fi
}

assert_empty() {
	_value="$1"
	_message="${2:-Value should be empty}"

	if [ -z "${_value}" ]; then
		test_pass "${_message}"
		return 0
	else
		test_fail "${_message}" "Value is not empty: '${_value}'"
		return 1
	fi
}

assert_not_empty() {
	_value="$1"
	_message="${2:-Value should not be empty}"

	if [ -n "${_value}" ]; then
		test_pass "${_message}"
		return 0
	else
		test_fail "${_message}" "Value is empty"
		return 1
	fi
}

# ============================================================================
# Test Result Reporting
# ============================================================================

test_pass() {
	_message="$1"
	TEST_PASSED=$((TEST_PASSED + 1))

	if [ "${TEST_USE_COLOR}" = "true" ]; then
		printf "  ${TEST_COLOR_GREEN}✓${TEST_COLOR_RESET} %s: %s\n" "${CURRENT_TEST}" "${_message}"
	else
		printf "  PASS %s: %s\n" "${CURRENT_TEST}" "${_message}"
	fi
}

test_fail() {
	_message="$1"
	_details="${2-}"
	TEST_FAILED=$((TEST_FAILED + 1))

	if [ "${TEST_USE_COLOR}" = "true" ]; then
		printf "  ${TEST_COLOR_RED}✗${TEST_COLOR_RESET} %s: %s\n" "${CURRENT_TEST}" "${_message}"
		if [ -n "${_details}" ]; then
			printf "    ${TEST_COLOR_GRAY}%s${TEST_COLOR_RESET}\n" "${_details}"
		fi
	else
		printf "  FAIL %s: %s\n" "${CURRENT_TEST}" "${_message}"
		if [ -n "${_details}" ]; then
			printf "    %s\n" "${_details}"
		fi
	fi
}

test_skip() {
	_reason="$1"
	TEST_SKIPPED=$((TEST_SKIPPED + 1))

	if [ "${TEST_USE_COLOR}" = "true" ]; then
		printf "  ${TEST_COLOR_YELLOW}⊘${TEST_COLOR_RESET} %s: SKIPPED - %s\n" "${CURRENT_TEST}" "${_reason}"
	else
		printf "  SKIP %s: %s\n" "${CURRENT_TEST}" "${_reason}"
	fi
}

# ============================================================================
# Test Summary
# ============================================================================

test_summary() {
	printf "\n"
	if [ "${TEST_USE_COLOR}" = "true" ]; then
		printf "${TEST_COLOR_BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${TEST_COLOR_RESET}\n"
		printf "Total: %d | ${TEST_COLOR_GREEN}Passed: %d${TEST_COLOR_RESET} | ${TEST_COLOR_RED}Failed: %d${TEST_COLOR_RESET} | ${TEST_COLOR_YELLOW}Skipped: %d${TEST_COLOR_RESET}\n" \
			"${TEST_COUNT}" "${TEST_PASSED}" "${TEST_FAILED}" "${TEST_SKIPPED}"
		printf "${TEST_COLOR_BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${TEST_COLOR_RESET}\n"
	else
		printf "======================================================\n"
		printf "Total: %d | Passed: %d | Failed: %d | Skipped: %d\n" \
			"${TEST_COUNT}" "${TEST_PASSED}" "${TEST_FAILED}" "${TEST_SKIPPED}"
		printf "======================================================\n"
	fi

	if [ "${TEST_FAILED}" -gt 0 ]; then
		return 1
	fi
	return 0
}

# ============================================================================
# Test Isolation and Cleanup
# ============================================================================

test_setup() {
	# Create isolated temp directory for test
	TEST_TEMP_DIR=$(mktemp -d)
	TEST_TEMP_FILES="${TEST_TEMP_DIR}"
}

test_teardown() {
	# Clean up temp files
	if [ -n "${TEST_TEMP_DIR}" ] && [ -d "${TEST_TEMP_DIR}" ]; then
		rm -rf "${TEST_TEMP_DIR}"
	fi
	TEST_TEMP_DIR=""
	TEST_TEMP_FILES=""
}

create_test_file() {
	_filename="$1"
	_content="${2-}"

	_filepath="${TEST_TEMP_DIR}/${_filename}"
	echo "${_content}" >"${_filepath}"
	echo "${_filepath}"
}

get_test_dir() {
	echo "${TEST_TEMP_DIR}"
}

# ============================================================================
# Mock Functions
# ============================================================================

mock_command() {
	_cmd_name="$1"
	_mock_output="${2-}"
	_mock_exit="${3:-0}"

	# Create mock executable in temp dir
	_mock_path="${TEST_TEMP_DIR}/${_cmd_name}"
	cat >"${_mock_path}" <<EOF
#!/bin/sh
echo "${_mock_output}"
exit ${_mock_exit}
EOF
	chmod +x "${_mock_path}"

	# Add to PATH
	export PATH="${TEST_TEMP_DIR}:${PATH}"

	echo "${_mock_path}"
}

mock_function() {
	_func_name="$1"
	_mock_output="${2-}"
	_mock_exit="${3:-0}"

	# Redefine the function
	eval "${_func_name}() {
		echo '${_mock_output}'
		return ${_mock_exit}
	}"
}

# ============================================================================
# Utilities
# ============================================================================

run_test_script() {
	_script="$1"
	shift
	sh "${_script}" "$@"
}

capture_output() {
	_command="$1"
	eval "${_command}" 2>&1
}

silence_output() {
	_command="$1"
	eval "${_command}" >/dev/null 2>&1
}
