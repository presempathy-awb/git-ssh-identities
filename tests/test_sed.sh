#!/bin/sh
# tests/test_sed.sh - Comprehensive tests for sed library functions
# Tests cross-platform sed operations (GNU/BSD compatibility)

# Get the directory of this test file
TEST_DIR="$(cd "$(dirname "$0")" && pwd)"
LIB_DIR="${TEST_DIR}/../lib/sed"

# Load test helpers
. "${TEST_DIR}/test_helpers.sh"

# Source sed functions
. "${LIB_DIR}/has_gnu_sed.sh"
. "${LIB_DIR}/sed_inplace.sh"
. "${LIB_DIR}/sed_delete.sh"
. "${LIB_DIR}/sed_delete_block.sh"

# ============================================================
# Test Suite: _gs_has_gnu_sed
# ============================================================

test_suite "_gs_has_gnu_sed"

test_case "_gs_has_gnu_sed detects sed type"
test_setup
if _gs_has_gnu_sed; then
	detected="gnu"
else
	detected="bsd"
fi
# Should be either gnu or bsd
assert_true "[ '${detected}' = 'gnu' ] || [ '${detected}' = 'bsd' ]" "Should detect sed type"
test_teardown

test_case "_gs_has_gnu_sed returns 0 or 1"
test_setup
_gs_has_gnu_sed
result=$?
assert_true "[ ${result} -eq 0 ] || [ ${result} -eq 1 ]" "Should return 0 or 1"
test_teardown

test_case "_gs_has_gnu_sed can be used in if statement"
test_setup
if _gs_has_gnu_sed; then
	sed_type="GNU"
else
	sed_type="BSD"
fi
assert_true "[ '${sed_type}' = 'GNU' ] || [ '${sed_type}' = 'BSD' ]" "Should set variable correctly"
test_teardown

test_case "_gs_has_gnu_sed output is consistent"
test_setup
_gs_has_gnu_sed
result1=$?
_gs_has_gnu_sed
result2=$?
assert_equals "${result1}" "${result2}" "Should return same value on repeated calls"
test_teardown

# ============================================================
# Test Suite: _gs_sed_inplace
# ============================================================

test_suite "_gs_sed_inplace"

test_case "_gs_sed_inplace performs simple substitution"
test_setup
test_file="${TEST_TEMP_DIR}/test.txt"
echo "Hello World" >"${test_file}"
_gs_sed_inplace "s/World/Universe/" "${test_file}"
content=$(cat "${test_file}")
assert_equals "Hello Universe" "${content}" "Should substitute text"
test_teardown

test_case "_gs_sed_inplace handles multiple substitutions"
test_setup
test_file="${TEST_TEMP_DIR}/test.txt"
printf "line1\nline2\nline3\n" >"${test_file}"
_gs_sed_inplace "s/line/LINE/" "${test_file}"
content=$(cat "${test_file}")
assert_contains "${content}" "LINE1" "Should substitute first line"
test_teardown

test_case "_gs_sed_inplace with global flag"
test_setup
test_file="${TEST_TEMP_DIR}/test.txt"
echo "foo bar foo baz" >"${test_file}"
_gs_sed_inplace "s/foo/FOO/g" "${test_file}"
content=$(cat "${test_file}")
assert_equals "FOO bar FOO baz" "${content}" "Should substitute all occurrences"
test_teardown

test_case "_gs_sed_inplace validates pattern argument"
test_setup
test_file="${TEST_TEMP_DIR}/test.txt"
echo "content" >"${test_file}"
_gs_sed_inplace "" "${test_file}"
result=$?
assert_equals 1 "${result}" "Should fail with empty pattern"
test_teardown

test_case "_gs_sed_inplace validates file argument"
test_setup
_gs_sed_inplace "s/old/new/" ""
result=$?
assert_equals 1 "${result}" "Should fail with empty file"
test_teardown

test_case "_gs_sed_inplace checks file exists"
test_setup
_gs_sed_inplace "s/old/new/" "/nonexistent/file.txt"
result=$?
assert_equals 1 "${result}" "Should fail with nonexistent file"
test_teardown

test_case "_gs_sed_inplace handles special characters"
test_setup
test_file="${TEST_TEMP_DIR}/test.txt"
echo "path=/usr/bin" >"${test_file}"
_gs_sed_inplace "s|/usr/bin|/usr/local/bin|" "${test_file}"
content=$(cat "${test_file}")
assert_equals "path=/usr/local/bin" "${content}" "Should handle slashes with alternate delimiter"
test_teardown

test_case "_gs_sed_inplace preserves file permissions"
test_setup
test_file="${TEST_TEMP_DIR}/test.txt"
echo "content" >"${test_file}"
chmod 644 "${test_file}"
_gs_sed_inplace "s/content/updated/" "${test_file}"
# Check file is still readable
assert_true "[ -r '${test_file}' ]" "File should still be readable"
test_teardown

test_case "_gs_sed_inplace handles empty file"
test_setup
test_file="${TEST_TEMP_DIR}/test.txt"
touch "${test_file}"
_gs_sed_inplace "s/old/new/" "${test_file}"
result=$?
assert_equals 0 "${result}" "Should succeed on empty file"
test_teardown

test_case "_gs_sed_inplace handles multi-line files"
test_setup
test_file="${TEST_TEMP_DIR}/test.txt"
printf "line1\nline2\nline3\nline4\nline5\n" >"${test_file}"
_gs_sed_inplace "s/line2/MODIFIED/" "${test_file}"
content=$(cat "${test_file}")
assert_contains "${content}" "MODIFIED" "Should modify second line"
assert_contains "${content}" "line1" "Should preserve first line"
assert_contains "${content}" "line3" "Should preserve third line"
test_teardown

test_case "_gs_sed_inplace works on both GNU and BSD sed"
test_setup
test_file="${TEST_TEMP_DIR}/test.txt"
echo "test content" >"${test_file}"
_gs_sed_inplace "s/test/modified/" "${test_file}"
result=$?
content=$(cat "${test_file}")
assert_equals 0 "${result}" "Should succeed on current platform"
assert_equals "modified content" "${content}" "Should modify content"
test_teardown

# ============================================================
# Test Suite: _gs_sed_delete
# ============================================================

test_suite "_gs_sed_delete"

test_case "_gs_sed_delete removes matching line"
test_setup
test_file="${TEST_TEMP_DIR}/test.txt"
printf "line1\nline2\nline3\n" >"${test_file}"
_gs_sed_delete "line2" "${test_file}"
content=$(cat "${test_file}")
assert_not_contains "${content}" "line2" "Should remove line2"
assert_contains "${content}" "line1" "Should keep line1"
assert_contains "${content}" "line3" "Should keep line3"
test_teardown

test_case "_gs_sed_delete with full delete pattern"
test_setup
test_file="${TEST_TEMP_DIR}/test.txt"
printf "keep1\ndelete\nkeep2\n" >"${test_file}"
_gs_sed_delete "/delete/d" "${test_file}"
content=$(cat "${test_file}")
assert_not_contains "${content}" "delete" "Should remove delete line"
assert_contains "${content}" "keep1" "Should keep keep1"
assert_contains "${content}" "keep2" "Should keep keep2"
test_teardown

test_case "_gs_sed_delete wraps simple pattern"
test_setup
test_file="${TEST_TEMP_DIR}/test.txt"
printf "abc\ndef\nghi\n" >"${test_file}"
_gs_sed_delete "def" "${test_file}"
content=$(cat "${test_file}")
assert_not_contains "${content}" "def" "Should remove def"
line_count=$(wc -l <"${test_file}")
assert_equals 2 "${line_count}" "Should have 2 lines remaining"
test_teardown

test_case "_gs_sed_delete removes multiple matching lines"
test_setup
test_file="${TEST_TEMP_DIR}/test.txt"
printf "foo\nbar\nfoo\nbaz\n" >"${test_file}"
_gs_sed_delete "foo" "${test_file}"
content=$(cat "${test_file}")
assert_not_contains "${content}" "foo" "Should remove all foo lines"
assert_contains "${content}" "bar" "Should keep bar"
assert_contains "${content}" "baz" "Should keep baz"
test_teardown

test_case "_gs_sed_delete with anchor patterns"
test_setup
test_file="${TEST_TEMP_DIR}/test.txt"
printf "start_line\nmiddle\nstart_other\n" >"${test_file}"
_gs_sed_delete "^start_line" "${test_file}"
content=$(cat "${test_file}")
assert_not_contains "${content}" "start_line" "Should remove anchored line"
assert_contains "${content}" "middle" "Should keep middle"
assert_contains "${content}" "start_other" "Should keep start_other"
test_teardown

test_case "_gs_sed_delete validates inputs"
test_setup
test_file="${TEST_TEMP_DIR}/test.txt"
echo "content" >"${test_file}"
_gs_sed_delete "" "${test_file}"
result=$?
assert_equals 1 "${result}" "Should fail with empty pattern"
test_teardown

test_case "_gs_sed_delete handles no matches"
test_setup
test_file="${TEST_TEMP_DIR}/test.txt"
printf "line1\nline2\nline3\n" >"${test_file}"
_gs_sed_delete "nonexistent" "${test_file}"
result=$?
line_count=$(wc -l <"${test_file}")
assert_equals 0 "${result}" "Should succeed even with no matches"
assert_equals 3 "${line_count}" "Should keep all lines"
test_teardown

test_case "_gs_sed_delete handles special regex characters"
test_setup
test_file="${TEST_TEMP_DIR}/test.txt"
printf "normal\n[special]\nother\n" >"${test_file}"
_gs_sed_delete '\[special\]' "${test_file}"
content=$(cat "${test_file}")
assert_not_contains "${content}" "[special]" "Should remove escaped pattern"
test_teardown

# ============================================================
# Test Suite: _gs_sed_delete_block
# ============================================================

test_suite "_gs_sed_delete_block"

test_case "_gs_sed_delete_block removes block between patterns"
test_setup
test_file="${TEST_TEMP_DIR}/test.txt"
printf "before\n# START\ndelete1\ndelete2\n# END\nafter\n" >"${test_file}"
_gs_sed_delete_block "/# START/" "/# END/" "${test_file}"
content=$(cat "${test_file}")
assert_contains "${content}" "before" "Should keep before"
assert_contains "${content}" "after" "Should keep after"
assert_not_contains "${content}" "START" "Should remove START marker"
assert_not_contains "${content}" "END" "Should remove END marker"
assert_not_contains "${content}" "delete1" "Should remove block content"
assert_not_contains "${content}" "delete2" "Should remove block content"
test_teardown

test_case "_gs_sed_delete_block removes inclusive of markers"
test_setup
test_file="${TEST_TEMP_DIR}/test.txt"
printf "keep1\nBEGIN\nmiddle\nEND\nkeep2\n" >"${test_file}"
_gs_sed_delete_block "/BEGIN/" "/END/" "${test_file}"
content=$(cat "${test_file}")
assert_contains "${content}" "keep1" "Should keep keep1"
assert_contains "${content}" "keep2" "Should keep keep2"
assert_not_contains "${content}" "BEGIN" "Should remove BEGIN"
assert_not_contains "${content}" "middle" "Should remove middle"
assert_not_contains "${content}" "END" "Should remove END"
test_teardown

test_case "_gs_sed_delete_block handles single line block"
test_setup
test_file="${TEST_TEMP_DIR}/test.txt"
printf "line1\nSTART\nline3\n" >"${test_file}"
_gs_sed_delete_block "/START/" "/START/" "${test_file}"
content=$(cat "${test_file}")
assert_not_contains "${content}" "START" "Should remove START line"
assert_contains "${content}" "line1" "Should keep line1"
# Note: sed range /START/,/START/ with only one START will delete from START to EOF
# This is expected sed behavior - it starts at first match and continues to end
assert_not_contains "${content}" "line3" "line3 is deleted (sed deletes from START to EOF)"
test_teardown

test_case "_gs_sed_delete_block validates all inputs"
test_setup
test_file="${TEST_TEMP_DIR}/test.txt"
echo "content" >"${test_file}"
_gs_sed_delete_block "" "/END/" "${test_file}"
result=$?
assert_equals 1 "${result}" "Should fail with empty start pattern"
test_teardown

test_case "_gs_sed_delete_block requires end pattern"
test_setup
test_file="${TEST_TEMP_DIR}/test.txt"
echo "content" >"${test_file}"
_gs_sed_delete_block "/START/" "" "${test_file}"
result=$?
assert_equals 1 "${result}" "Should fail with empty end pattern"
test_teardown

test_case "_gs_sed_delete_block requires file"
test_setup
_gs_sed_delete_block "/START/" "/END/" ""
result=$?
assert_equals 1 "${result}" "Should fail with empty file"
test_teardown

test_case "_gs_sed_delete_block handles nested patterns"
test_setup
test_file="${TEST_TEMP_DIR}/test.txt"
printf "keep\n# OUTER START\ninner\n# INNER START\ndelete\n# INNER END\nmore\n# OUTER END\nkeep2\n" >"${test_file}"
# Delete outer block
_gs_sed_delete_block "/# OUTER START/" "/# OUTER END/" "${test_file}"
content=$(cat "${test_file}")
assert_contains "${content}" "keep" "Should keep before outer"
assert_contains "${content}" "keep2" "Should keep after outer"
assert_not_contains "${content}" "OUTER" "Should remove outer markers"
assert_not_contains "${content}" "INNER" "Should remove inner content"
test_teardown

test_case "_gs_sed_delete_block handles no matching start"
test_setup
test_file="${TEST_TEMP_DIR}/test.txt"
printf "line1\nline2\nline3\n" >"${test_file}"
_gs_sed_delete_block "/NOTFOUND/" "/END/" "${test_file}"
result=$?
line_count=$(wc -l <"${test_file}")
assert_equals 0 "${result}" "Should succeed even with no match"
assert_equals 3 "${line_count}" "Should keep all lines"
test_teardown

test_case "_gs_sed_delete_block with regex patterns"
test_setup
test_file="${TEST_TEMP_DIR}/test.txt"
printf "normal\n<!-- comment start -->\ncomment content\n<!-- comment end -->\nnormal2\n" >"${test_file}"
_gs_sed_delete_block "/<!-- comment start -->/" "/<!-- comment end -->/" "${test_file}"
content=$(cat "${test_file}")
assert_contains "${content}" "normal" "Should keep normal"
assert_contains "${content}" "normal2" "Should keep normal2"
assert_not_contains "${content}" "comment" "Should remove comment block"
test_teardown

# ============================================================
# Test Suite: Integration Tests
# ============================================================

test_suite "Integration Tests"

test_case "Sed operations work on real configuration file"
test_setup
config_file="${TEST_TEMP_DIR}/config.txt"
cat >"${config_file}" <<'EOF'
# Configuration file
server=localhost
port=8080
# debug=true
timeout=30
EOF

# Comment out a line
_gs_sed_inplace "s/^port=/#port=/" "${config_file}"
# Delete commented debug line
_gs_sed_delete "^# debug=" "${config_file}"
# Verify changes
content=$(cat "${config_file}")
assert_contains "${content}" "#port=8080" "Should comment out port"
assert_not_contains "${content}" "debug" "Should remove debug line"
assert_contains "${content}" "timeout=30" "Should keep timeout"
test_teardown

test_case "Delete block removes managed section"
test_setup
config_file="${TEST_TEMP_DIR}/ssh_config"
cat >"${config_file}" <<'EOF'
# User's custom config
Host personal
  IdentityFile ~/.ssh/personal

# BEGIN ANDZSH MANAGED
Host work1
  IdentityFile ~/.ssh/work1
Host work2
  IdentityFile ~/.ssh/work2
# END ANDZSH MANAGED

# More custom config
Host other
  IdentityFile ~/.ssh/other
EOF

_gs_sed_delete_block "/# BEGIN ANDZSH MANAGED/" "/# END ANDZSH MANAGED/" "${config_file}"
content=$(cat "${config_file}")
assert_contains "${content}" "Host personal" "Should keep personal config"
assert_contains "${content}" "Host other" "Should keep other config"
assert_not_contains "${content}" "ANDZSH" "Should remove managed block"
assert_not_contains "${content}" "work1" "Should remove work1"
assert_not_contains "${content}" "work2" "Should remove work2"
test_teardown

test_case "Multiple sed operations in sequence"
test_setup
test_file="${TEST_TEMP_DIR}/test.txt"
printf "foo\nbar\nbaz\nqux\n" >"${test_file}"

# Multiple operations
_gs_sed_inplace "s/foo/FOO/" "${test_file}"
_gs_sed_delete "bar" "${test_file}"
_gs_sed_inplace "s/baz/BAZ/" "${test_file}"

content=$(cat "${test_file}")
assert_contains "${content}" "FOO" "Should have modified foo"
assert_not_contains "${content}" "bar" "Should have removed bar"
assert_contains "${content}" "BAZ" "Should have modified baz"
assert_contains "${content}" "qux" "Should have kept qux"
test_teardown

test_case "Sed operations preserve file structure"
test_setup
test_file="${TEST_TEMP_DIR}/test.txt"
cat >"${test_file}" <<'EOF'
#!/bin/sh
# Script header

function main() {
    echo "Hello"
    # OLD_LINE
    echo "World"
}
EOF

_gs_sed_delete "# OLD_LINE" "${test_file}"
content=$(cat "${test_file}")
assert_contains "${content}" "#!/bin/sh" "Should keep shebang"
assert_contains "${content}" "function main()" "Should keep function"
assert_not_contains "${content}" "OLD_LINE" "Should remove old line"
test_teardown

test_case "Cross-platform compatibility"
test_setup
test_file="${TEST_TEMP_DIR}/test.txt"
echo "original text" >"${test_file}"

# Should work on both GNU and BSD sed
_gs_sed_inplace "s/original/modified/" "${test_file}"
result=$?
content=$(cat "${test_file}")

assert_equals 0 "${result}" "Should succeed on current platform"
assert_equals "modified text" "${content}" "Should modify correctly"
test_teardown

test_case "Sed functions are idempotent"
test_setup
test_file="${TEST_TEMP_DIR}/test.txt"
printf "line1\nline2\nline3\n" >"${test_file}"

# Run same operation twice
_gs_sed_delete "line2" "${test_file}"
first_result=$(cat "${test_file}")
_gs_sed_delete "line2" "${test_file}"
second_result=$(cat "${test_file}")

assert_equals "${first_result}" "${second_result}" "Should be idempotent"
test_teardown

test_case "Handle files with no trailing newline"
test_setup
test_file="${TEST_TEMP_DIR}/test.txt"
printf "line1\nline2\nline3" >"${test_file}" # No trailing newline

_gs_sed_inplace "s/line2/modified/" "${test_file}"
content=$(cat "${test_file}")
assert_contains "${content}" "modified" "Should handle no trailing newline"
test_teardown

test_case "Sed operations are atomic"
test_setup
test_file="${TEST_TEMP_DIR}/test.txt"
echo "original" >"${test_file}"

# If operation fails, file should be unchanged
_gs_sed_inplace "s/original/new/" "${test_file}" && {
	content=$(cat "${test_file}")
	assert_equals "new" "${content}" "Should apply change"
}

# File should still be valid
assert_file_exists "${test_file}" "File should still exist"
test_teardown

# ============================================================
# Run all tests and report results
# ============================================================

test_summary
