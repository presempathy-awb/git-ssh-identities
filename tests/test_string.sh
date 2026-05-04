#!/bin/sh
# Comprehensive tests for string library functions

# Get script directory
TEST_DIR="$(cd "$(dirname "$0")" && pwd)"
LIB_DIR="${TEST_DIR}/../lib/string"

# Load test helpers
. "${TEST_DIR}/test_helpers.sh"

# Source string library functions directly
. "${LIB_DIR}/basename.sh"
. "${LIB_DIR}/dirname.sh"
. "${LIB_DIR}/get_ext.sh"
. "${LIB_DIR}/remove_ext.sh"
. "${LIB_DIR}/to_lower.sh"
. "${LIB_DIR}/to_upper.sh"

# ============================================================================
# basename tests
# ============================================================================

test_suite "basename"

test_case "basename extracts filename from path"
test_setup
result=$(_gs_basename "/path/to/file.txt")
assert_equals "file.txt" "${result}" "Should extract filename"
test_teardown

test_case "basename handles path without directory"
test_setup
result=$(_gs_basename "file.txt")
assert_equals "file.txt" "${result}" "Should return filename as-is"
test_teardown

test_case "basename handles trailing slash"
test_setup
result=$(_gs_basename "/path/to/dir/")
assert_equals "dir" "${result}" "Should handle trailing slash"
test_teardown

# ============================================================================
# dirname tests
# ============================================================================

test_suite "dirname"

test_case "dirname extracts directory from path"
test_setup
result=$(_gs_dirname "/path/to/file.txt")
assert_equals "/path/to" "${result}" "Should extract directory"
test_teardown

test_case "dirname handles root path"
test_setup
result=$(_gs_dirname "/file.txt")
assert_equals "/" "${result}" "Should return root"
test_teardown

test_case "dirname handles relative path"
test_setup
result=$(_gs_dirname "path/to/file.txt")
assert_equals "path/to" "${result}" "Should handle relative path"
test_teardown

# ============================================================================
# get_ext tests
# ============================================================================

test_suite "get_ext"

test_case "get_ext extracts file extension"
test_setup
result=$(_gs_get_ext "file.txt")
assert_equals "txt" "${result}" "Should extract extension"
test_teardown

test_case "get_ext handles multiple dots"
test_setup
result=$(_gs_get_ext "archive.tar.gz")
assert_equals "gz" "${result}" "Should extract last extension"
test_teardown

test_case "get_ext returns empty for no extension"
test_setup
result=$(_gs_get_ext "filename")
assert_empty "${result}" "Should return empty for no extension"
test_teardown

test_case "get_ext handles hidden files"
test_setup
result=$(_gs_get_ext ".bashrc")
assert_equals "bashrc" "${result}" "Should handle hidden files"
test_teardown

# ============================================================================
# remove_ext tests
# ============================================================================

test_suite "remove_ext"

test_case "remove_ext removes extension"
test_setup
result=$(_gs_remove_ext "file.txt")
assert_equals "file" "${result}" "Should remove extension"
test_teardown

test_case "remove_ext handles multiple dots"
test_setup
result=$(_gs_remove_ext "archive.tar.gz")
assert_equals "archive.tar" "${result}" "Should remove only last extension"
test_teardown

test_case "remove_ext returns unchanged if no extension"
test_setup
result=$(_gs_remove_ext "filename")
assert_equals "filename" "${result}" "Should return unchanged"
test_teardown

# ============================================================================
# to_lower tests
# ============================================================================

test_suite "to_lower"

test_case "to_lower converts uppercase to lowercase"
test_setup
result=$(_gs_to_lower "HELLO")
assert_equals "hello" "${result}" "Should convert to lowercase"
test_teardown

test_case "to_lower handles mixed case"
test_setup
result=$(_gs_to_lower "HeLLo WoRLd")
assert_equals "hello world" "${result}" "Should convert mixed case"
test_teardown

test_case "to_lower leaves lowercase unchanged"
test_setup
result=$(_gs_to_lower "already lowercase")
assert_equals "already lowercase" "${result}" "Should leave unchanged"
test_teardown

test_case "to_lower handles numbers and symbols"
test_setup
result=$(_gs_to_lower "Test123!@#")
assert_equals "test123!@#" "${result}" "Should preserve numbers and symbols"
test_teardown

# ============================================================================
# to_upper tests
# ============================================================================

test_suite "to_upper"

test_case "to_upper converts lowercase to uppercase"
test_setup
result=$(_gs_to_upper "hello")
assert_equals "HELLO" "${result}" "Should convert to uppercase"
test_teardown

test_case "to_upper handles mixed case"
test_setup
result=$(_gs_to_upper "HeLLo WoRLd")
assert_equals "HELLO WORLD" "${result}" "Should convert mixed case"
test_teardown

test_case "to_upper leaves uppercase unchanged"
test_setup
result=$(_gs_to_upper "ALREADY UPPERCASE")
assert_equals "ALREADY UPPERCASE" "${result}" "Should leave unchanged"
test_teardown

test_case "to_upper handles numbers and symbols"
test_setup
result=$(_gs_to_upper "test123!@#")
assert_equals "TEST123!@#" "${result}" "Should preserve numbers and symbols"
test_teardown

# ============================================================================
# Integration tests
# ============================================================================

test_suite "string integration"

test_case "full path manipulation workflow"
test_setup
path="/home/user/documents/report_2026.tar.gz"
dir=$(_gs_dirname "${path}")
file=$(_gs_basename "${path}")
base=$(_gs_remove_ext "${file}")
ext=$(_gs_get_ext "${file}")

assert_equals "/home/user/documents" "${dir}" "Should extract directory"
assert_equals "report_2026.tar.gz" "${file}" "Should extract filename"
assert_equals "report_2026.tar" "${base}" "Should remove extension"
assert_equals "gz" "${ext}" "Should extract extension"
test_teardown

test_case "case conversion roundtrip"
test_setup
original="Test String 123"
lower=$(_gs_to_lower "${original}")
upper=$(_gs_to_upper "${original}")
back_to_lower=$(_gs_to_lower "${upper}")

assert_equals "test string 123" "${lower}" "Should convert to lower"
assert_equals "TEST STRING 123" "${upper}" "Should convert to upper"
assert_equals "${lower}" "${back_to_lower}" "Should roundtrip correctly"
test_teardown

# ============================================================================
# Summary
# ============================================================================

test_summary
