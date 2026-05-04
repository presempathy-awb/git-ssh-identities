#!/bin/sh
# Tests for rebuild detection functionality
# Tests check_needs_rebuild.sh, prompt_rebuild.sh, and load_and_check_rebuild.sh

# Load test framework
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
. "${SCRIPT_DIR}/test_helpers.sh"

# Load library for testing
LIB_DIR="${SCRIPT_DIR}/../lib"
. "${LIB_DIR}/git-lib.compiled.sh"

# ============================================================================
# Test Suite Setup
# ============================================================================

test_suite "Rebuild Detection"

# Setup test environment
setup_rebuild_test() {
	TEST_TEMP_DIR="$(mktemp -d)"
	TEST_LIB_DIR="${TEST_TEMP_DIR}/lib"
	TEST_BUILD_DIR="${TEST_TEMP_DIR}/_build"
	TEST_COMPILED="${TEST_LIB_DIR}/compiled.sh"
	TEST_REBUILD_SCRIPT="${TEST_BUILD_DIR}/rebuild.sh"

	mkdir -p "${TEST_LIB_DIR}" "${TEST_BUILD_DIR}"

	# Create a dummy compiled library
	echo "#!/bin/sh" >"${TEST_COMPILED}"
	echo "test_function() { echo 'test'; }" >>"${TEST_COMPILED}"

	# Create a dummy rebuild script
	cat >"${TEST_REBUILD_SCRIPT}" <<'EOF'
#!/bin/sh
# Dummy rebuild script for testing
touch "${TEST_COMPILED}"
exit 0
EOF
	chmod +x "${TEST_REBUILD_SCRIPT}"

	# Create some source files
	mkdir -p "${TEST_LIB_DIR}/module1"
	echo "#!/bin/sh" >"${TEST_LIB_DIR}/module1/func1.sh"
	echo "#!/bin/sh" >"${TEST_LIB_DIR}/module1/func2.sh"
}

teardown_rebuild_test() {
	if [ -n "${TEST_TEMP_DIR}" ] && [ -d "${TEST_TEMP_DIR}" ]; then
		rm -rf "${TEST_TEMP_DIR}"
	fi
}

# ============================================================================
# Tests: check_needs_rebuild
# ============================================================================

test_it "check_needs_rebuild returns 1 when compiled library is up-to-date"
setup_rebuild_test

# Touch compiled lib to make it newer
sleep 1
touch "${TEST_COMPILED}"

# Should not need rebuild
if _gs_check_needs_rebuild "${TEST_COMPILED}" "${TEST_LIB_DIR}"; then
	test_fail "Expected no rebuild needed"
else
	test_pass
fi

teardown_rebuild_test
test_done

test_it "check_needs_rebuild returns 0 when source files are newer"
setup_rebuild_test

# Touch a source file to make it newer
sleep 1
touch "${TEST_LIB_DIR}/module1/func1.sh"

# Should need rebuild
if _gs_check_needs_rebuild "${TEST_COMPILED}" "${TEST_LIB_DIR}"; then
	test_pass
else
	test_fail "Expected rebuild needed"
fi

teardown_rebuild_test
test_done

test_it "check_needs_rebuild returns 0 when compiled library missing"
setup_rebuild_test

rm "${TEST_COMPILED}"

# Should need rebuild
if _gs_check_needs_rebuild "${TEST_COMPILED}" "${TEST_LIB_DIR}"; then
	test_pass
else
	test_fail "Expected rebuild needed when compiled lib missing"
fi

teardown_rebuild_test
test_done

test_it "check_needs_rebuild handles invalid inputs"
setup_rebuild_test

# Empty compiled path
if _gs_check_needs_rebuild "" "${TEST_LIB_DIR}"; then
	test_fail "Should fail with empty compiled path"
fi

# Empty lib dir
if _gs_check_needs_rebuild "${TEST_COMPILED}" ""; then
	test_fail "Should fail with empty lib dir"
fi

# Non-existent lib dir
if _gs_check_needs_rebuild "${TEST_COMPILED}" "/nonexistent"; then
	test_fail "Should fail with non-existent lib dir"
fi

test_pass

teardown_rebuild_test
test_done

test_it "check_needs_rebuild ignores compiled files"
setup_rebuild_test

# Create compiled files in lib dir (should be ignored)
echo "#!/bin/sh" >"${TEST_LIB_DIR}/module1/compiled.sh"
echo "#!/bin/sh" >"${TEST_LIB_DIR}/module1/compiled.min.sh"

sleep 1
touch "${TEST_COMPILED}"
touch "${TEST_LIB_DIR}/module1/compiled.sh"
touch "${TEST_LIB_DIR}/module1/compiled.min.sh"

# Should not need rebuild (compiled files are ignored)
if _gs_check_needs_rebuild "${TEST_COMPILED}" "${TEST_LIB_DIR}"; then
	test_fail "Should ignore compiled files"
else
	test_pass
fi

teardown_rebuild_test
test_done

# ============================================================================
# Tests: prompt_rebuild (basic functionality, without user interaction)
# ============================================================================

test_it "prompt_rebuild detects when no rebuild needed"
setup_rebuild_test

# Make compiled newer
sleep 1
touch "${TEST_COMPILED}"

# Should not prompt (return 0)
_gs_prompt_rebuild "${TEST_COMPILED}" "${TEST_LIB_DIR}" "${TEST_REBUILD_SCRIPT}"
result=$?

assert_equals 0 "${result}" "Expected return code 0 when no rebuild needed"

teardown_rebuild_test
test_done

test_it "prompt_rebuild validates inputs"
setup_rebuild_test

# Missing compiled path
if _gs_prompt_rebuild "" "${TEST_LIB_DIR}" "${TEST_REBUILD_SCRIPT}"; then
	test_fail "Should fail with empty compiled path"
fi

# Missing lib dir
if _gs_prompt_rebuild "${TEST_COMPILED}" "" "${TEST_REBUILD_SCRIPT}"; then
	test_fail "Should fail with empty lib dir"
fi

# Missing rebuild script
if _gs_prompt_rebuild "${TEST_COMPILED}" "${TEST_LIB_DIR}" ""; then
	test_fail "Should fail with empty rebuild script"
fi

# Non-existent rebuild script
if _gs_prompt_rebuild "${TEST_COMPILED}" "${TEST_LIB_DIR}" "/nonexistent"; then
	test_fail "Should fail with non-existent rebuild script"
fi

test_pass

teardown_rebuild_test
test_done

# ============================================================================
# Tests: load_and_check_rebuild
# ============================================================================

test_it "load_and_check_rebuild succeeds when no rebuild needed"
setup_rebuild_test

# Make compiled newer
sleep 1
touch "${TEST_COMPILED}"

if _gs_load_and_check_rebuild "${TEST_COMPILED}" "${TEST_LIB_DIR}" "${TEST_REBUILD_SCRIPT}"; then
	test_pass
else
	test_fail "Expected success when no rebuild needed"
fi

teardown_rebuild_test
test_done

test_it "load_and_check_rebuild handles missing rebuild script gracefully"
setup_rebuild_test

# Remove rebuild script
rm "${TEST_REBUILD_SCRIPT}"

# Should still succeed (just skip check)
if _gs_load_and_check_rebuild "${TEST_COMPILED}" "${TEST_LIB_DIR}" "${TEST_REBUILD_SCRIPT}"; then
	test_pass
else
	test_fail "Should succeed even without rebuild script"
fi

teardown_rebuild_test
test_done

test_it "load_and_check_rebuild validates inputs"
setup_rebuild_test

# Empty compiled path
if _gs_load_and_check_rebuild "" "${TEST_LIB_DIR}" "${TEST_REBUILD_SCRIPT}"; then
	test_fail "Should fail with empty compiled path"
fi

# Empty lib dir
if _gs_load_and_check_rebuild "${TEST_COMPILED}" "" "${TEST_REBUILD_SCRIPT}"; then
	test_fail "Should fail with empty lib dir"
fi

# Empty rebuild script
if _gs_load_and_check_rebuild "${TEST_COMPILED}" "${TEST_LIB_DIR}" ""; then
	test_fail "Should fail with empty rebuild script"
fi

test_pass

teardown_rebuild_test
test_done

# ============================================================================
# Test Summary
# ============================================================================

test_summary
