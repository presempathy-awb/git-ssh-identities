#!/bin/sh
# tests/run_all_tests.sh - Run all test suites for git-setup installer
# Main test runner that executes all test files and reports results
#
# Usage:
#   sh run_all_tests.sh              # Verbose mode (shows all output)
#   TEST_QUIET=1 sh run_all_tests.sh # Quiet mode (hides passing tests)
#
# Environment Variables:
#   TEST_QUIET=1  - Hide passing test details, show only failures (default: off)

# Get the directory of this script
TEST_DIR="$(cd "$(dirname "$0")" && pwd)"

# Check quiet mode (default: verbose)
TEST_QUIET="${TEST_QUIET:-0}"

# Colors for output
if [ -t 1 ]; then
	COLOR_RESET='\033[0m'
	COLOR_GREEN='\033[0;32m'
	COLOR_RED='\033[0;31m'
	COLOR_YELLOW='\033[0;33m'
	COLOR_CYAN='\033[0;36m'
	COLOR_BLUE='\033[0;34m'
else
	COLOR_RESET=''
	COLOR_GREEN=''
	COLOR_RED=''
	COLOR_YELLOW=''
	COLOR_CYAN=''
	COLOR_BLUE=''
fi

# Filter output to remove PASS lines (used in quiet mode)
filter_pass_lines() {
	if [ "${TEST_QUIET}" = "1" ]; then
		grep -v "PASS" || true
	else
		cat
	fi
}

# Print header
print_header() {
	printf "\n${COLOR_CYAN}════════════════════════════════════════════════════════════════${COLOR_RESET}\n"
	printf "${COLOR_CYAN}  %s${COLOR_RESET}\n" "$1"
	printf "${COLOR_CYAN}════════════════════════════════════════════════════════════════${COLOR_RESET}\n\n"
}

# Print test file header
print_test_header() {
	printf "${COLOR_BLUE}▶ Running: %s${COLOR_RESET}\n" "$1"
}

# Print result
print_result() {
	_status="$1"
	_name="$2"
	_time="$3"

	if [ "${_status}" = "PASS" ]; then
		printf "  ${COLOR_GREEN}✓ PASS${COLOR_RESET} %s (%.2fs)\n" "${_name}" "${_time}"
	else
		printf "  ${COLOR_RED}✗ FAIL${COLOR_RESET} %s (%.2fs)\n" "${_name}" "${_time}"
	fi
}

# Initialize counters
total_files=0
passed_files=0
failed_files=0
total_time=0
failed_test_list=""
passed_test_list=""

# Create temporary directory for storing test outputs
TEMP_DIR=$(mktemp -d 2>/dev/null || mktemp -d -t 'test_output')
trap 'rm -rf "${TEMP_DIR}"' EXIT INT TERM

# Capture system info for debugging
SYSTEM_INFO="OS: $(uname -s) $(uname -r)
Shell: ${SHELL:-/bin/sh}
Test Directory: ${TEST_DIR}
Timestamp: $(date -u '+%Y-%m-%d %H:%M:%S UTC')"

# List of test files to run
test_files="
test_string.sh
test_list.sh
test_log.sh
test_platform.sh
test_sed.sh
test_file.sh
test_ui.sh
test_git.sh
"

print_header "Git-Setup Installer Test Suite"

printf "Test directory: ${COLOR_YELLOW}%s${COLOR_RESET}\n" "${TEST_DIR}"

if [ "${TEST_QUIET}" = "1" ]; then
	printf "Mode: ${COLOR_CYAN}QUIET${COLOR_RESET} (hiding passing tests)\n"
fi

printf "\n"

# Run each test file
for test_file in ${test_files}; do
	# Skip if it's just whitespace
	[ -z "${test_file}" ] && continue

	test_path="${TEST_DIR}/${test_file}"

	# Check if test file exists
	if [ ! -f "${test_path}" ]; then
		printf "${COLOR_YELLOW}⚠ SKIP${COLOR_RESET} %s (file not found)\n" "${test_file}"
		continue
	fi

	# Check if test file is executable
	if [ ! -x "${test_path}" ]; then
		chmod +x "${test_path}" 2>/dev/null || true
	fi

	total_files=$((total_files + 1))

	# In quiet mode, don't show anything for test start
	if [ "${TEST_QUIET}" != "1" ]; then
		print_test_header "${test_file}"
	fi

	# Run the test and capture start time
	start_time=$(date +%s)

	# Create output file for this test
	test_output_file="${TEMP_DIR}/${test_file}.output"
	test_exit_file="${TEMP_DIR}/${test_file}.exit"

	# Run test in subshell to isolate environment, capture output and exit code
	(
		cd "${TEST_DIR}" && sh "${test_path}" >"${test_output_file}" 2>&1
		echo "$?" >"${test_exit_file}"
	)
	test_exit_code=$(cat "${test_exit_file}")

	end_time=$(date +%s)
	elapsed=$((end_time - start_time))
	total_time=$((total_time + elapsed))

	if [ "${test_exit_code}" -eq 0 ]; then
		passed_files=$((passed_files + 1))
		passed_test_list="${passed_test_list}${test_file}\n"

		# In quiet mode, don't show passing tests at all
		if [ "${TEST_QUIET}" != "1" ]; then
			cat "${test_output_file}"
			print_result "PASS" "${test_file}" "${elapsed}"
		fi
		rm -f "${test_output_file}" "${test_exit_file}"
	else
		failed_files=$((failed_files + 1))
		failed_test_list="${failed_test_list}${test_file}\n"

		# Always show failures
		if [ "${TEST_QUIET}" = "1" ]; then
			printf "${COLOR_RED}✗ FAIL${COLOR_RESET} %s (%.2fs)\n" "${test_file}" "${elapsed}"
			printf "${COLOR_YELLOW}Failures and Errors:${COLOR_RESET}\n"
			# Filter to show only FAIL lines, error messages, and summary - explicitly hide PASS lines
			grep -E "(FAIL|ERROR|error|Total:|Expected:|Condition was:|does not contain)" "${test_output_file}" | filter_pass_lines | tail -n 30 | sed 's/^/  /'
			printf "\n"
		else
			cat "${test_output_file}"
			print_result "FAIL" "${test_file}" "${elapsed}"
		fi
	fi

	if [ "${TEST_QUIET}" != "1" ]; then
		printf "\n"
	fi
done

# Print summary
print_header "Test Summary"

printf "Total test files:    ${COLOR_BLUE}%d${COLOR_RESET}\n" "${total_files}"
printf "Passed:              ${COLOR_GREEN}%d${COLOR_RESET}\n" "${passed_files}"
printf "Failed:              ${COLOR_RED}%d${COLOR_RESET}\n" "${failed_files}"
printf "Total time:          ${COLOR_YELLOW}%ds${COLOR_RESET}\n\n" "${total_time}"

# Calculate success rate
if [ "${total_files}" -gt 0 ]; then
	success_rate=$((passed_files * 100 / total_files))
	printf "Success rate:        "
	if [ "${success_rate}" -eq 100 ]; then
		printf "${COLOR_GREEN}%d%%${COLOR_RESET}\n\n" "${success_rate}"
	elif [ "${success_rate}" -ge 80 ]; then
		printf "${COLOR_YELLOW}%d%%${COLOR_RESET}\n\n" "${success_rate}"
	else
		printf "${COLOR_RED}%d%%${COLOR_RESET}\n\n" "${success_rate}"
	fi
fi

# Print detailed failed tests summary if any
if [ "${failed_files}" -gt 0 ]; then
	print_header "Failed Tests Details"

	printf "%b" "${failed_test_list}" | while IFS= read -r failed_test; do
		if [ -n "${failed_test}" ]; then
			printf "${COLOR_RED}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${COLOR_RESET}\n"
			printf "${COLOR_RED}✗ %s${COLOR_RESET}\n" "${failed_test}"
			printf "${COLOR_RED}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${COLOR_RESET}\n"

			output_file="${TEMP_DIR}/${failed_test}.output"
			if [ -f "${output_file}" ]; then
				# Show last 30 lines of output for failed test (filter PASS lines in quiet mode)
				printf "\n${COLOR_YELLOW}Last 30 lines of output:${COLOR_RESET}\n"
				tail -n 30 "${output_file}" | filter_pass_lines | sed 's/^/  /'
			else
				printf "\n${COLOR_YELLOW}No output captured${COLOR_RESET}\n"
			fi
			printf "\n"
		fi
	done
	printf "\n"

	# Print LLM-optimized summary
	print_header "LLM Debug Summary (Copy/Paste Friendly)"

	printf "╔══════════════════════════════════════════════════════════════════════════════╗\n"
	printf "║                    TEST FAILURE REPORT - READY FOR LLM ANALYSIS               ║\n"
	printf "╚══════════════════════════════════════════════════════════════════════════════╝\n\n"

	printf "## System Information\n"
	printf "%s\n\n" "${SYSTEM_INFO}"

	printf "## Test Results Summary\n"
	printf "Total Tests: %d | Passed: %d | Failed: %d | Success Rate: %d%%\n\n" \
		"${total_files}" "${passed_files}" "${failed_files}" "$((passed_files * 100 / total_files))"

	printf "## Passed Tests\n"
	printf "Count: %d tests passed\n\n" "${passed_files}"

	printf "## Failed Tests (Detailed)\n"
	printf "%b" "${failed_test_list}" | while IFS= read -r failed_test; do
		if [ -n "${failed_test}" ]; then
			printf "\n### Test: %s\n" "${failed_test}"
			printf "File Path: %s/%s\n" "${TEST_DIR}" "${failed_test}"

			# Get test file stats
			test_path="${TEST_DIR}/${failed_test}"
			if [ -f "${test_path}" ]; then
				line_count=$(wc -l <"${test_path}" 2>/dev/null || echo "unknown")
				file_size=$(ls -lh "${test_path}" 2>/dev/null | awk '{print $5}' || echo "unknown")
				printf "File Size: %s | Lines: %s\n" "${file_size}" "${line_count}"
			fi

			# Analyze output for common error patterns
			output_file="${TEMP_DIR}/${failed_test}.output"
			if [ -f "${output_file}" ]; then
				error_count=$(grep -ic "error" "${output_file}")
				fail_count=$(grep -ic "fail" "${output_file}")
				assert_count=$(grep -ic "assert" "${output_file}")
				printf "Error Indicators: %d errors, %d failures, %d assertions\n" \
					"${error_count}" "${fail_count}" "${assert_count}"
			fi

			printf "\nFull Output:\n"
			printf '```\n'
			if [ -f "${output_file}" ]; then
				filter_pass_lines <"${output_file}"
			else
				printf "(No output captured)\n"
			fi
			printf '```\n'

			# Extract key error lines
			if [ -f "${output_file}" ]; then
				printf "\nKey Error Lines:\n"
				printf '```\n'
				grep -i -E "(error|fail|assert.*fail|expected|actual)" "${output_file}" | filter_pass_lines | head -n 15 || echo "(No specific error patterns found)"
				printf '```\n'
			fi
		fi
	done
	printf "\n"

	printf "## Debugging Suggestions\n"
	printf "1. Review the full output above for error messages and stack traces\n"
	printf "2. Check 'Key Error Lines' section for specific failure points\n"
	printf "3. Check if test dependencies are properly installed\n"
	printf "4. Verify test file permissions: ls -la %s/\n" "${TEST_DIR}"
	printf "5. Run individual failed tests with verbose output:\n"
	printf "%b" "${failed_test_list}" | while IFS= read -r failed_test; do
		[ -n "${failed_test}" ] && printf "   sh -x %s/%s\n" "${TEST_DIR}" "${failed_test}"
	done
	printf "6. Check for environment-specific issues (paths, shell compatibility)\n"
	printf "7. Review recent changes to the test files or code under test\n"
	printf "8. Look for patterns across multiple failures (common root cause)\n\n"

	printf "## Environment Context\n"
	printf "Working Directory: %s\n" "$(pwd)"
	printf "User: %s\n" "$(whoami 2>/dev/null || echo 'unknown')"
	printf "PATH: %s\n" "${PATH}"
	if command -v git >/dev/null 2>&1; then
		printf "Git Version: %s\n" "$(git --version 2>/dev/null || echo 'N/A')"
	fi
	printf "\n"

	printf "╔══════════════════════════════════════════════════════════════════════════════╗\n"
	printf "║  Copy the above section to your LLM for detailed analysis and solutions      ║\n"
	printf "╚══════════════════════════════════════════════════════════════════════════════╝\n\n"
fi

# Exit with appropriate code
if [ "${failed_files}" -gt 0 ]; then
	printf "${COLOR_RED}✗ Some tests failed${COLOR_RESET}\n"
	exit 1
else
	printf "${COLOR_GREEN}✓ All tests passed!${COLOR_RESET}\n"
	exit 0
fi
