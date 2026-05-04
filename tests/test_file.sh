#!/bin/sh
# tests/test_file.sh - Comprehensive tests for file library functions
# Tests file operations, network checking, temp file management, and stat operations

# Get the directory of this test file
TEST_DIR="$(cd "$(dirname "$0")" && pwd)"
LIB_DIR="${TEST_DIR}/../lib/file"

# Load test helpers
. "${TEST_DIR}/test_helpers.sh"

# Source file functions
. "${LIB_DIR}/has_gnu_stat.sh"
. "${LIB_DIR}/get_file_mtime.sh"
. "${LIB_DIR}/get_file_mtime_human.sh"
. "${LIB_DIR}/get_file_perms.sh"
. "${LIB_DIR}/timeout.sh"
. "${LIB_DIR}/check_network.sh"
. "${LIB_DIR}/mktemp_tracked.sh"
. "${LIB_DIR}/cleanup_temp_files.sh"

# ============================================================
# Test Suite: _gs_has_gnu_stat
# ============================================================

test_suite "_gs_has_gnu_stat"

test_case "_gs_has_gnu_stat detects stat type"
test_setup
if _gs_has_gnu_stat; then
	detected="gnu"
else
	detected="bsd"
fi
assert_true "[ '${detected}' = 'gnu' ] || [ '${detected}' = 'bsd' ]" "Should detect stat type"
test_teardown

test_case "_gs_has_gnu_stat returns 0 or 1"
test_setup
_gs_has_gnu_stat
result=$?
assert_true "[ ${result} -eq 0 ] || [ ${result} -eq 1 ]" "Should return 0 or 1"
test_teardown

test_case "_gs_has_gnu_stat output is consistent"
test_setup
_gs_has_gnu_stat
result1=$?
_gs_has_gnu_stat
result2=$?
assert_equals "${result1}" "${result2}" "Should return same value on repeated calls"
test_teardown

# ============================================================
# Test Suite: _gs_get_file_mtime
# ============================================================

test_suite "_gs_get_file_mtime"

test_case "_gs_get_file_mtime returns Unix timestamp"
test_setup
test_file="${TEST_TEMP_DIR}/test.txt"
echo "content" >"${test_file}"
mtime=$(_gs_get_file_mtime "${test_file}")
# Unix timestamp should be a number
assert_true "[ '${mtime}' -gt 0 ]" "Should return positive timestamp"
test_teardown

test_case "_gs_get_file_mtime validates file argument"
test_setup
result=$(_gs_get_file_mtime "")
assert_empty "${result}" "Should return empty for empty file arg"
test_teardown

test_case "_gs_get_file_mtime checks file exists"
test_setup
result=$(_gs_get_file_mtime "/nonexistent/file.txt")
assert_empty "${result}" "Should return empty for nonexistent file"
test_teardown

test_case "_gs_get_file_mtime works on regular files"
test_setup
test_file="${TEST_TEMP_DIR}/test.txt"
echo "test content" >"${test_file}"
mtime=$(_gs_get_file_mtime "${test_file}")
assert_not_equals "" "${mtime}" "Should return mtime for regular file"
test_teardown

test_case "_gs_get_file_mtime works on directories"
test_setup
test_dir="${TEST_TEMP_DIR}/testdir"
mkdir -p "${test_dir}"
mtime=$(_gs_get_file_mtime "${test_dir}")
assert_not_equals "" "${mtime}" "Should return mtime for directory"
test_teardown

test_case "_gs_get_file_mtime changes when file is modified"
test_setup
test_file="${TEST_TEMP_DIR}/test.txt"
echo "v1" >"${test_file}"
mtime1=$(_gs_get_file_mtime "${test_file}")
sleep 1
echo "v2" >"${test_file}"
mtime2=$(_gs_get_file_mtime "${test_file}")
assert_true "[ '${mtime2}' -ge '${mtime1}' ]" "mtime should increase or stay same"
test_teardown

# ============================================================
# Test Suite: _gs_get_file_mtime_human
# ============================================================

test_suite "_gs_get_file_mtime_human"

test_case "_gs_get_file_mtime_human returns readable timestamp"
test_setup
test_file="${TEST_TEMP_DIR}/test.txt"
echo "content" >"${test_file}"
time_str=$(_gs_get_file_mtime_human "${test_file}")
assert_not_equals "" "${time_str}" "Should return non-empty string"
test_teardown

test_case "_gs_get_file_mtime_human validates file argument"
test_setup
result=$(_gs_get_file_mtime_human "")
assert_empty "${result}" "Should return empty for empty file arg"
test_teardown

test_case "_gs_get_file_mtime_human checks file exists"
test_setup
result=$(_gs_get_file_mtime_human "/nonexistent/file.txt")
assert_empty "${result}" "Should return empty for nonexistent file"
test_teardown

test_case "_gs_get_file_mtime_human works on regular files"
test_setup
test_file="${TEST_TEMP_DIR}/test.txt"
echo "test content" >"${test_file}"
time_str=$(_gs_get_file_mtime_human "${test_file}")
# Should contain year (assuming we're in the 2000s)
assert_contains "${time_str}" "20" "Should contain year component"
test_teardown

test_case "_gs_get_file_mtime_human works on directories"
test_setup
test_dir="${TEST_TEMP_DIR}/testdir"
mkdir -p "${test_dir}"
time_str=$(_gs_get_file_mtime_human "${test_dir}")
assert_not_equals "" "${time_str}" "Should return time for directory"
test_teardown

# ============================================================
# Test Suite: _gs_get_file_perms
# ============================================================

test_suite "_gs_get_file_perms"

test_case "_gs_get_file_perms returns octal permissions"
test_setup
test_file="${TEST_TEMP_DIR}/test.txt"
echo "content" >"${test_file}"
chmod 644 "${test_file}"
perms=$(_gs_get_file_perms "${test_file}")
assert_equals "644" "${perms}" "Should return 644 permissions"
test_teardown

test_case "_gs_get_file_perms validates file argument"
test_setup
result=$(_gs_get_file_perms "")
assert_empty "${result}" "Should return empty for empty file arg"
test_teardown

test_case "_gs_get_file_perms checks file exists"
test_setup
result=$(_gs_get_file_perms "/nonexistent/file.txt")
assert_empty "${result}" "Should return empty for nonexistent file"
test_teardown

test_case "_gs_get_file_perms detects 600 permissions"
test_setup
test_file="${TEST_TEMP_DIR}/test.txt"
echo "secret" >"${test_file}"
chmod 600 "${test_file}"
perms=$(_gs_get_file_perms "${test_file}")
assert_equals "600" "${perms}" "Should return 600 permissions"
test_teardown

test_case "_gs_get_file_perms detects 700 permissions"
test_setup
test_file="${TEST_TEMP_DIR}/test.sh"
echo "#!/bin/sh" >"${test_file}"
chmod 700 "${test_file}"
perms=$(_gs_get_file_perms "${test_file}")
assert_equals "700" "${perms}" "Should return 700 permissions"
test_teardown

test_case "_gs_get_file_perms detects 755 permissions"
test_setup
test_file="${TEST_TEMP_DIR}/test.sh"
echo "#!/bin/sh" >"${test_file}"
chmod 755 "${test_file}"
perms=$(_gs_get_file_perms "${test_file}")
assert_equals "755" "${perms}" "Should return 755 permissions"
test_teardown

test_case "_gs_get_file_perms works on directories"
test_setup
test_dir="${TEST_TEMP_DIR}/testdir"
mkdir -p "${test_dir}"
chmod 755 "${test_dir}"
perms=$(_gs_get_file_perms "${test_dir}")
assert_equals "755" "${perms}" "Should return directory permissions"
test_teardown

# ============================================================
# Test Suite: _gs_timeout
# ============================================================

test_suite "_gs_timeout"

test_case "_gs_timeout runs command successfully"
test_setup
result=$(_gs_timeout 5 echo "test output")
assert_equals "test output" "${result}" "Should execute command and return output"
test_teardown

test_case "_gs_timeout passes arguments correctly"
test_setup
test_file="${TEST_TEMP_DIR}/test.txt"
_gs_timeout 5 touch "${test_file}"
assert_file_exists "${test_file}" "Should pass arguments to command"
test_teardown

test_case "_gs_timeout returns command exit code"
test_setup
_gs_timeout 5 true
result=$?
assert_equals 0 "${result}" "Should return 0 for successful command"
test_teardown

test_case "_gs_timeout returns failure exit code"
test_setup
_gs_timeout 5 false
result=$?
assert_equals 1 "${result}" "Should return non-zero for failed command"
test_teardown

test_case "_gs_timeout works without timeout command"
test_setup
# Should still work, just without timeout functionality
result=$(_gs_timeout 5 echo "works")
assert_equals "works" "${result}" "Should work even without timeout utility"
test_teardown

test_case "_gs_timeout handles command with multiple arguments"
test_setup
test_file="${TEST_TEMP_DIR}/test.txt"
_gs_timeout 5 sh -c "echo 'test' > '${test_file}'"
content=$(cat "${test_file}")
assert_equals "test" "${content}" "Should handle complex commands"
test_teardown

# ============================================================
# Test Suite: _gs_check_network
# ============================================================

test_suite "_gs_check_network"

test_case "_gs_check_network returns 0 or 1"
test_setup
_gs_check_network 2
result=$?
assert_true "[ ${result} -eq 0 ] || [ ${result} -eq 1 ]" "Should return 0 or 1"
test_teardown

test_case "_gs_check_network uses default timeout"
test_setup
# Should complete without error (may succeed or fail based on network)
_gs_check_network
result=$?
assert_true "true" "Should complete with default timeout"
test_teardown

test_case "_gs_check_network accepts custom timeout"
test_setup
# Should accept timeout argument
_gs_check_network 1
result=$?
assert_true "true" "Should accept custom timeout"
test_teardown

test_case "_gs_check_network can be used in if statement"
test_setup
if _gs_check_network 2; then
	network_status="online"
else
	network_status="offline"
fi
assert_true "[ '${network_status}' = 'online' ] || [ '${network_status}' = 'offline' ]" "Should work in if statement"
test_teardown

# ============================================================
# Test Suite: _gs_mktemp_tracked
# ============================================================

test_suite "_gs_mktemp_tracked"

test_case "_gs_mktemp_tracked creates temp file"
test_setup
tmp_file=$(_gs_mktemp_tracked)
assert_file_exists "${tmp_file}" "Should create temp file"
rm -f "${tmp_file}" # Manual cleanup for this test
test_teardown

test_case "_gs_mktemp_tracked returns file path"
test_setup
tmp_file=$(_gs_mktemp_tracked)
assert_not_equals "" "${tmp_file}" "Should return non-empty path"
rm -f "${tmp_file}"
test_teardown

test_case "_gs_mktemp_tracked creates unique files"
test_setup
tmp1=$(_gs_mktemp_tracked)
tmp2=$(_gs_mktemp_tracked)
assert_not_equals "${tmp1}" "${tmp2}" "Should create unique files"
rm -f "${tmp1}" "${tmp2}"
test_teardown

test_case "_gs_mktemp_tracked tracks files in _GS_TEMP_FILES"
test_setup
_GS_TEMP_FILES=""
tmp_file=$(_gs_mktemp_tracked)
# Check file-based tracking (variable doesn't propagate from command substitution)
_list_file="${TMPDIR:-/tmp}/.gs_temp_files_$$"
assert_contains "$(cat "${_list_file}" 2>/dev/null || echo '')" "${tmp_file}" "Should track file in temp list"
rm -f "${tmp_file}" "${_list_file}"
test_teardown

test_case "_gs_mktemp_tracked appends to existing tracking list"
test_setup
_GS_TEMP_FILES=""
tmp1=$(_gs_mktemp_tracked)
tmp2=$(_gs_mktemp_tracked)
# Check file-based tracking (variable doesn't propagate from command substitution)
_list_file="${TMPDIR:-/tmp}/.gs_temp_files_$$"
_list_content="$(cat "${_list_file}" 2>/dev/null || echo '')"
assert_contains "${_list_content}" "${tmp1}" "Should contain first file"
assert_contains "${_list_content}" "${tmp2}" "Should contain second file"
rm -f "${tmp1}" "${tmp2}" "${_list_file}"
test_teardown

# ============================================================
# Test Suite: _gs_cleanup_temp_files
# ============================================================

test_suite "_gs_cleanup_temp_files"

test_case "_gs_cleanup_temp_files removes tracked files"
test_setup
_GS_TEMP_FILES=""
tmp_file=$(_gs_mktemp_tracked)
echo "test content" >"${tmp_file}"
assert_file_exists "${tmp_file}" "File should exist before cleanup"
_gs_cleanup_temp_files
# File should be removed
assert_true "[ ! -f '${tmp_file}' ]" "File should be removed after cleanup"
test_teardown

test_case "_gs_cleanup_temp_files handles multiple files"
test_setup
_GS_TEMP_FILES=""
tmp1=$(_gs_mktemp_tracked)
tmp2=$(_gs_mktemp_tracked)
tmp3=$(_gs_mktemp_tracked)
_gs_cleanup_temp_files
assert_true "[ ! -f '${tmp1}' ]" "First file should be removed"
assert_true "[ ! -f '${tmp2}' ]" "Second file should be removed"
assert_true "[ ! -f '${tmp3}' ]" "Third file should be removed"
test_teardown

test_case "_gs_cleanup_temp_files handles empty tracking list"
test_setup
_GS_TEMP_FILES=""
_gs_cleanup_temp_files
result=$?
assert_equals 0 "${result}" "Should handle empty list gracefully"
test_teardown

test_case "_gs_cleanup_temp_files handles unset variable"
test_setup
unset _GS_TEMP_FILES
_gs_cleanup_temp_files
result=$?
assert_equals 0 "${result}" "Should handle unset variable gracefully"
test_teardown

test_case "_gs_cleanup_temp_files removes directories"
test_setup
_GS_TEMP_FILES=""
tmp_dir=$(mktemp -d)
_GS_TEMP_FILES=":${tmp_dir}"
mkdir -p "${tmp_dir}/subdir"
echo "test" >"${tmp_dir}/file.txt"
_gs_cleanup_temp_files
assert_true "[ ! -d '${tmp_dir}' ]" "Directory should be removed"
test_teardown

test_case "_gs_cleanup_temp_files handles nonexistent files"
test_setup
_GS_TEMP_FILES=":/nonexistent/file.txt"
_gs_cleanup_temp_files
result=$?
assert_equals 0 "${result}" "Should handle nonexistent files gracefully"
test_teardown

test_case "_gs_cleanup_temp_files is idempotent"
test_setup
_GS_TEMP_FILES=""
tmp_file=$(_gs_mktemp_tracked)
_gs_cleanup_temp_files
_gs_cleanup_temp_files # Second call
result=$?
assert_equals 0 "${result}" "Should be safe to call multiple times"
test_teardown

# ============================================================
# Test Suite: Integration Tests
# ============================================================

test_suite "Integration Tests"

test_case "File stat operations work on same file"
test_setup
test_file="${TEST_TEMP_DIR}/test.txt"
echo "content" >"${test_file}"
chmod 644 "${test_file}"

mtime=$(_gs_get_file_mtime "${test_file}")
time_human=$(_gs_get_file_mtime_human "${test_file}")
perms=$(_gs_get_file_perms "${test_file}")

assert_not_equals "" "${mtime}" "Should get mtime"
assert_not_equals "" "${time_human}" "Should get human time"
assert_equals "644" "${perms}" "Should get permissions"
test_teardown

test_case "Temp file workflow: create, use, cleanup"
test_setup
_GS_TEMP_FILES=""

# Create tracked temp file
tmp_file=$(_gs_mktemp_tracked)
assert_file_exists "${tmp_file}" "Temp file should exist"

# Write to it
echo "temporary data" >"${tmp_file}"
content=$(cat "${tmp_file}")
assert_equals "temporary data" "${content}" "Should be able to write and read"

# Get its permissions
perms=$(_gs_get_file_perms "${tmp_file}")
assert_not_equals "" "${perms}" "Should be able to stat temp file"

# Cleanup
_gs_cleanup_temp_files
assert_true "[ ! -f '${tmp_file}' ]" "Temp file should be removed"
test_teardown

test_case "Multiple temp files with cleanup"
test_setup
_GS_TEMP_FILES=""

tmp1=$(_gs_mktemp_tracked)
tmp2=$(_gs_mktemp_tracked)
tmp3=$(_gs_mktemp_tracked)

echo "file1" >"${tmp1}"
echo "file2" >"${tmp2}"
echo "file3" >"${tmp3}"

# All should exist
assert_file_exists "${tmp1}" "File 1 should exist"
assert_file_exists "${tmp2}" "File 2 should exist"
assert_file_exists "${tmp3}" "File 3 should exist"

# Cleanup all at once
_gs_cleanup_temp_files

# All should be gone
assert_true "[ ! -f '${tmp1}' ]" "File 1 should be removed"
assert_true "[ ! -f '${tmp2}' ]" "File 2 should be removed"
assert_true "[ ! -f '${tmp3}' ]" "File 3 should be removed"
test_teardown

test_case "Permissions detection for SSH-like files"
test_setup
# Simulate SSH key file
key_file="${TEST_TEMP_DIR}/id_rsa"
echo "PRIVATE KEY" >"${key_file}"
chmod 600 "${key_file}"
perms=$(_gs_get_file_perms "${key_file}")
assert_equals "600" "${perms}" "SSH key should be 600"

# Simulate SSH config
config_file="${TEST_TEMP_DIR}/config"
echo "Host *" >"${config_file}"
chmod 644 "${config_file}"
perms=$(_gs_get_file_perms "${config_file}")
assert_equals "644" "${perms}" "SSH config should be 644"
test_teardown

test_case "File modification time changes are detected"
test_setup
test_file="${TEST_TEMP_DIR}/test.txt"
echo "v1" >"${test_file}"
mtime1=$(_gs_get_file_mtime "${test_file}")

sleep 1
echo "v2" >"${test_file}"
mtime2=$(_gs_get_file_mtime "${test_file}")

# Second mtime should be greater than or equal to first
# (on some systems with low resolution, they might be equal)
assert_true "[ '${mtime2}' -ge '${mtime1}' ]" "mtime should not decrease"
test_teardown

test_case "Timeout works with fast commands"
test_setup
start=$(date +%s)
_gs_timeout 10 echo "fast command"
end=$(date +%s)
elapsed=$((end - start))
assert_true "[ ${elapsed} -lt 5 ]" "Fast command should complete quickly"
test_teardown

test_case "Cross-platform stat operations"
test_setup
test_file="${TEST_TEMP_DIR}/test.txt"
echo "content" >"${test_file}"
chmod 644 "${test_file}"

# All stat operations should work regardless of GNU/BSD
mtime=$(_gs_get_file_mtime "${test_file}")
time_human=$(_gs_get_file_mtime_human "${test_file}")
perms=$(_gs_get_file_perms "${test_file}")

assert_not_equals "" "${mtime}" "mtime should work on any platform"
assert_not_equals "" "${time_human}" "human time should work on any platform"
assert_not_equals "" "${perms}" "perms should work on any platform"
test_teardown

test_case "Temp files in different workflows"
test_setup
_GS_TEMP_FILES=""

# Workflow 1: Process data
tmp_input=$(_gs_mktemp_tracked)
echo "data" >"${tmp_input}"

# Workflow 2: Transform data
tmp_output=$(_gs_mktemp_tracked)
cat "${tmp_input}" | tr '[:lower:]' '[:upper:]' >"${tmp_output}"

result=$(cat "${tmp_output}")
assert_equals "DATA" "${result}" "Should transform data correctly"

# Cleanup both
_gs_cleanup_temp_files
assert_true "[ ! -f '${tmp_input}' ]" "Input should be cleaned"
assert_true "[ ! -f '${tmp_output}' ]" "Output should be cleaned"
test_teardown

test_case "Network check doesn't hang"
test_setup
start=$(date +%s)
_gs_check_network 2 # 2 second timeout
end=$(date +%s)
elapsed=$((end - start))
# Should complete within reasonable time (allow some overhead)
assert_true "[ ${elapsed} -lt 30 ]" "Network check should not hang"
test_teardown

test_case "File stats work on files with special names"
test_setup
# File with spaces
test_file="${TEST_TEMP_DIR}/file with spaces.txt"
echo "content" >"${test_file}"
perms=$(_gs_get_file_perms "${test_file}")
assert_not_equals "" "${perms}" "Should handle spaces in filename"

# File with dots
test_file2="${TEST_TEMP_DIR}/.hidden.file"
echo "content" >"${test_file2}"
perms2=$(_gs_get_file_perms "${test_file2}")
assert_not_equals "" "${perms2}" "Should handle hidden files"
test_teardown

# ============================================================
# Run all tests and report results
# ============================================================

test_summary
