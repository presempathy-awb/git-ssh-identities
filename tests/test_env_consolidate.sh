#!/bin/sh
# tests/test_env_consolidate.sh - Tests for env consolidate library

# Get the directory of this test file
TEST_DIR="$(cd "$(dirname "$0")" && pwd)"
LIB_DIR="${TEST_DIR}/../lib/env"

# Load test helpers
. "${TEST_DIR}/test_helpers.sh"

# Source the consolidate library
. "${LIB_DIR}/consolidate.sh"

# ============================================================
# Test Suite: Basic Functionality
# ============================================================

test_suite "Basic Functionality"

test_case "consolidate.sh script exists"
test_setup
assert_file_exists "${LIB_DIR}/consolidate.sh" "consolidate.sh should exist"
test_teardown

test_case "consolidate.sh is executable"
test_setup
if [ -x "${LIB_DIR}/consolidate.sh" ]; then
	result=0
else
	result=1
fi
assert_equals 0 "${result}" "consolidate.sh should be executable"
test_teardown

test_case "_gs_env_consolidate function exists"
test_setup
type _gs_env_consolidate >/dev/null 2>&1
result=$?
assert_equals 0 "${result}" "Function should be defined"
test_teardown

test_case "_gs_extract_env_vars function exists"
test_setup
type _gs_extract_env_vars >/dev/null 2>&1
result=$?
assert_equals 0 "${result}" "Helper function should be defined"
test_teardown

# ============================================================
# Test Suite: Environment Variable Extraction
# ============================================================

test_suite "Environment Variable Extraction"

test_case "Extracts simple variable assignment"
test_setup
mkdir -p "${TEST_TEMP_DIR}/test"
echo 'SIMPLE_VAR=value' >"${TEST_TEMP_DIR}/test/vars.sh"

_gs_env_consolidate "${TEST_TEMP_DIR}/test" "${TEST_TEMP_DIR}/output.env" >/dev/null 2>&1

assert_file_exists "${TEST_TEMP_DIR}/output.env" "Should create output file"
content=$(cat "${TEST_TEMP_DIR}/output.env")
assert_contains "${content}" "SIMPLE_VAR=value" "Should extract simple assignment"
test_teardown

test_case "Extracts exported variables"
test_setup
mkdir -p "${TEST_TEMP_DIR}/test"
echo 'export EXPORTED_VAR="exported"' >"${TEST_TEMP_DIR}/test/vars.sh"

_gs_env_consolidate "${TEST_TEMP_DIR}/test" "${TEST_TEMP_DIR}/output.env" >/dev/null 2>&1

content=$(cat "${TEST_TEMP_DIR}/output.env")
assert_contains "${content}" "EXPORTED_VAR=" "Should extract exported variable"
test_teardown

test_case "Extracts from TOML files"
test_setup
mkdir -p "${TEST_TEMP_DIR}/test"
cat >"${TEST_TEMP_DIR}/test/config.toml" <<'EOF'
TOML_VAR = "toml value"
EOF

_gs_env_consolidate "${TEST_TEMP_DIR}/test" "${TEST_TEMP_DIR}/output.env" >/dev/null 2>&1

content=$(cat "${TEST_TEMP_DIR}/output.env")
assert_contains "${content}" "TOML_VAR=" "Should extract from TOML"
test_teardown

test_case "Handles multiple file types"
test_setup
mkdir -p "${TEST_TEMP_DIR}/test"
echo 'SH_VAR=sh' >"${TEST_TEMP_DIR}/test/file.sh"
echo 'BASH_VAR=bash' >"${TEST_TEMP_DIR}/test/file.bash"
echo 'ENV_VAR=env' >"${TEST_TEMP_DIR}/test/.env"

_gs_env_consolidate "${TEST_TEMP_DIR}/test" "${TEST_TEMP_DIR}/output.env" >/dev/null 2>&1

content=$(cat "${TEST_TEMP_DIR}/output.env")
assert_contains "${content}" "SH_VAR=" "Should find .sh files"
assert_contains "${content}" "BASH_VAR=" "Should find .bash files"
assert_contains "${content}" "ENV_VAR=" "Should find .env files"
test_teardown

# ============================================================
# Test Suite: Deduplication
# ============================================================

test_suite "Deduplication"

test_case "Deduplicates variables from multiple files"
test_setup
mkdir -p "${TEST_TEMP_DIR}/test"
echo 'DUPE_VAR=first' >"${TEST_TEMP_DIR}/test/file1.sh"
echo 'DUPE_VAR=second' >"${TEST_TEMP_DIR}/test/file2.sh"

_gs_env_consolidate "${TEST_TEMP_DIR}/test" "${TEST_TEMP_DIR}/output.env" >/dev/null 2>&1

# Count occurrences (should be 1)
count=$(grep -c '^DUPE_VAR=' "${TEST_TEMP_DIR}/output.env")
assert_equals "1" "${count}" "Should have only one occurrence"
test_teardown

# ============================================================
# Test Suite: Path Exclusions
# ============================================================

test_suite "Path Exclusions"

test_case "Excludes .git directory"
test_setup
mkdir -p "${TEST_TEMP_DIR}/test/.git"
echo 'GIT_VAR=git' >"${TEST_TEMP_DIR}/test/.git/config.sh"
echo 'REAL_VAR=real' >"${TEST_TEMP_DIR}/test/vars.sh"

_gs_env_consolidate "${TEST_TEMP_DIR}/test" "${TEST_TEMP_DIR}/output.env" >/dev/null 2>&1

content=$(cat "${TEST_TEMP_DIR}/output.env")
assert_not_contains "${content}" "GIT_VAR=" "Should not include .git files"
assert_contains "${content}" "REAL_VAR=" "Should include regular files"
test_teardown

test_case "Excludes node_modules directory"
test_setup
mkdir -p "${TEST_TEMP_DIR}/test/node_modules"
echo 'NODE_VAR=node' >"${TEST_TEMP_DIR}/test/node_modules/config.sh"
echo 'REAL_VAR=real' >"${TEST_TEMP_DIR}/test/vars.sh"

_gs_env_consolidate "${TEST_TEMP_DIR}/test" "${TEST_TEMP_DIR}/output.env" >/dev/null 2>&1

content=$(cat "${TEST_TEMP_DIR}/output.env")
assert_not_contains "${content}" "NODE_VAR=" "Should not include node_modules"
assert_contains "${content}" "REAL_VAR=" "Should include regular files"
test_teardown

# ============================================================
# Test Suite: Output Format
# ============================================================

test_suite "Output Format"

test_case "Output includes header"
test_setup
mkdir -p "${TEST_TEMP_DIR}/test"
echo 'TEST_VAR=value' >"${TEST_TEMP_DIR}/test/vars.sh"

_gs_env_consolidate "${TEST_TEMP_DIR}/test" "${TEST_TEMP_DIR}/output.env" >/dev/null 2>&1

content=$(cat "${TEST_TEMP_DIR}/output.env")
assert_contains "${content}" "Consolidated Environment Variables" "Should have header"
assert_contains "${content}" "auto-generated" "Should mention auto-generation"
test_teardown

test_case "Output includes source attribution"
test_setup
mkdir -p "${TEST_TEMP_DIR}/test"
echo 'TEST_VAR=value' >"${TEST_TEMP_DIR}/test/source.sh"

_gs_env_consolidate "${TEST_TEMP_DIR}/test" "${TEST_TEMP_DIR}/output.env" >/dev/null 2>&1

content=$(cat "${TEST_TEMP_DIR}/output.env")
assert_contains "${content}" "# From:" "Should include source attribution"
assert_contains "${content}" "source.sh" "Should reference source file"
test_teardown

# ============================================================
# Test Suite: Edge Cases
# ============================================================

test_suite "Edge Cases"

test_case "Handles empty directory"
test_setup
mkdir -p "${TEST_TEMP_DIR}/test"

_gs_env_consolidate "${TEST_TEMP_DIR}/test" "${TEST_TEMP_DIR}/output.env" >/dev/null 2>&1
result=$?

assert_equals "0" "${result}" "Should handle empty directory without error"
test_teardown

test_case "Handles files without env vars"
test_setup
mkdir -p "${TEST_TEMP_DIR}/test"
echo '# Just a comment' >"${TEST_TEMP_DIR}/test/file.sh"
echo 'echo "hello"' >>"${TEST_TEMP_DIR}/test/file.sh"

_gs_env_consolidate "${TEST_TEMP_DIR}/test" "${TEST_TEMP_DIR}/output.env" >/dev/null 2>&1
result=$?

assert_equals "0" "${result}" "Should handle files without env vars"
test_teardown

test_case "Can be sourced as library"
test_setup
# This test itself sources the library, so we just verify the functions exist
type _gs_env_consolidate >/dev/null 2>&1
result=$?
assert_equals "0" "${result}" "Should be sourceable as library"
test_teardown

# ============================================================
# Run all tests and report results
# ============================================================

test_summary
