#!/bin/sh
# Comprehensive tests for list library functions

TEST_DIR="$(cd "$(dirname "$0")" && pwd)"
LIB_DIR="${TEST_DIR}/../lib/list"

. "${TEST_DIR}/test_helpers.sh"

# Source list library functions directly
. "${LIB_DIR}/list_add.sh"
. "${LIB_DIR}/list_contains.sh"
. "${LIB_DIR}/list_count.sh"
. "${LIB_DIR}/list_iterate.sh"

# ============================================================================
# list_add tests
# ============================================================================

test_suite "list_add"

test_case "list_add creates new list with first item"
test_setup
result=$(_gs_list_add "" "item1")
assert_equals "item1" "${result}" "Should create list with single item"
test_teardown

test_case "list_add appends to existing list"
test_setup
list="item1"
result=$(_gs_list_add "${list}" "item2")
assert_equals "item1:item2" "${result}" "Should append with colon separator"
test_teardown

test_case "list_add builds multi-item list"
test_setup
list=""
list=$(_gs_list_add "${list}" "a")
list=$(_gs_list_add "${list}" "b")
list=$(_gs_list_add "${list}" "c")
assert_equals "a:b:c" "${list}" "Should build list correctly"
test_teardown

# ============================================================================
# list_contains tests
# ============================================================================

test_suite "list_contains"

test_case "list_contains finds existing item"
test_setup
list="apple:banana:cherry"
if _gs_list_contains "${list}" "banana"; then
	test_pass "Should find item in list"
else
	test_fail "Should find item in list" "Item not found"
fi
test_teardown

test_case "list_contains returns false for missing item"
test_setup
list="apple:banana:cherry"
if ! _gs_list_contains "${list}" "grape"; then
	test_pass "Should not find missing item"
else
	test_fail "Should not find missing item" "Item incorrectly found"
fi
test_teardown

test_case "list_contains handles first item"
test_setup
list="first:second:third"
if _gs_list_contains "${list}" "first"; then
	test_pass "Should find first item"
else
	test_fail "Should find first item"
fi
test_teardown

test_case "list_contains handles last item"
test_setup
list="first:second:third"
if _gs_list_contains "${list}" "third"; then
	test_pass "Should find last item"
else
	test_fail "Should find last item"
fi
test_teardown

# ============================================================================
# list_count tests
# ============================================================================

test_suite "list_count"

test_case "list_count returns zero for empty list"
test_setup
count=$(_gs_list_count "")
assert_equals "0" "${count}" "Empty list should have count 0"
test_teardown

test_case "list_count counts single item"
test_setup
count=$(_gs_list_count "item1")
assert_equals "1" "${count}" "Single item list should have count 1"
test_teardown

test_case "list_count counts multiple items"
test_setup
count=$(_gs_list_count "a:b:c:d:e")
assert_equals "5" "${count}" "Should count all items"
test_teardown

# ============================================================================
# list_iterate tests
# ============================================================================

test_suite "list_iterate"

test_case "list_iterate processes all items"
test_setup
list="apple:banana:cherry"
count=0
_gs_list_iterate "${list}" | while read -r item; do
	count=$((count + 1))
done
# Note: Due to subshell, we test by checking output existence
output=$(_gs_list_iterate "${list}")
assert_contains "${output}" "apple" "Should output first item"
assert_contains "${output}" "banana" "Should output second item"
assert_contains "${output}" "cherry" "Should output third item"
test_teardown

test_case "list_iterate handles empty list"
test_setup
output=$(_gs_list_iterate "")
assert_empty "${output}" "Should produce no output for empty list"
test_teardown

# ============================================================================
# Integration tests
# ============================================================================

test_suite "list integration"

test_case "build and query list workflow"
test_setup
list=""
list=$(_gs_list_add "${list}" "git")
list=$(_gs_list_add "${list}" "ssh")
list=$(_gs_list_add "${list}" "curl")

count=$(_gs_list_count "${list}")
assert_equals "3" "${count}" "Should have 3 items"

if _gs_list_contains "${list}" "ssh"; then
	test_pass "Should find ssh in list"
else
	test_fail "Should find ssh in list"
fi

if ! _gs_list_contains "${list}" "vim"; then
	test_pass "Should not find vim in list"
else
	test_fail "Should not find vim in list"
fi
test_teardown

test_case "iterate and process each item"
test_setup
list="alpha:beta:gamma"
collected=""
_gs_list_iterate "${list}" | while read -r item; do
	upper=$(_gs_to_upper "${item}" 2>/dev/null || echo "${item}")
	collected="${collected}${upper} "
done
# Output exists test
output=$(_gs_list_iterate "${list}")
line_count=$(echo "${output}" | wc -l | tr -d ' ')
assert_equals "3" "${line_count}" "Should iterate 3 items"
test_teardown

test_summary
