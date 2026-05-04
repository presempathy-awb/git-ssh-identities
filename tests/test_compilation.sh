#!/bin/bash
# shellcheck shell=bash
# Test script for library compilation
# Tests both individual library compilation and master compilation

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LIB_DIR="${SCRIPT_DIR}"

# Colors for output
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

print_header() {
	echo -e "\n${BLUE}===================================================${NC}"
	echo -e "${BLUE}$1${NC}"
	echo -e "${BLUE}===================================================${NC}\n"
}

print_success() {
	echo -e "${GREEN}✓ $1${NC}"
}

print_error() {
	echo -e "${RED}✗ $1${NC}"
}

print_info() {
	echo -e "${YELLOW}→ $1${NC}"
}

# Load the loader framework
print_header "Loading Loader Framework"
. "${LIB_DIR}/_loader.sh"
if [ -n "${_LIB_DIR}" ]; then
	print_success "Loader framework initialized (_LIB_DIR=${_LIB_DIR})"
else
	print_error "Failed to initialize loader framework"
	exit 1
fi

# Test 1: Compile individual libraries
print_header "Test 1: Compiling Individual Libraries"

# Get list of all libraries (directories with _manifest.txt)
LIBRARIES=()
for lib_dir in "${LIB_DIR}"/*; do
	[ ! -d "${lib_dir}" ] && continue
	lib_name="$(basename "${lib_dir}")"
	[ "${lib_name}" = "_loader" ] && continue
	[ "${lib_name}" = "backup" ] && continue
	if [ -f "${lib_dir}/_manifest.txt" ]; then
		LIBRARIES+=("${lib_name}")
	fi
done

print_info "Found ${#LIBRARIES[@]} libraries to compile"
echo ""

COMPILED_COUNT=0
FAILED_COUNT=0
FAILED_LIBS=()

for lib in "${LIBRARIES[@]}"; do
	lib_dir="${LIB_DIR}/${lib}"
	manifest="${lib_dir}/_manifest.txt"
	output="${lib_dir}/_compiled.sh"

	echo -n "Compiling ${lib}... "

	if loader_compile_library "${lib_dir}" "${manifest}" "${output}" >/dev/null 2>&1; then
		# Verify the compiled file
		if [ -f "${output}" ] && [ -s "${output}" ]; then
			# Test syntax
			if bash -n "${output}" 2>/dev/null; then
				print_success "OK → ${lib}/_compiled.sh ($(wc -l <"${output}") lines)"
				COMPILED_COUNT=$((COMPILED_COUNT + 1))
			else
				print_error "SYNTAX ERROR"
				FAILED_COUNT=$((FAILED_COUNT + 1))
				FAILED_LIBS+=("${lib}")
			fi
		else
			print_error "EMPTY OUTPUT"
			FAILED_COUNT=$((FAILED_COUNT + 1))
			FAILED_LIBS+=("${lib}")
		fi
	else
		print_error "COMPILATION FAILED"
		FAILED_COUNT=$((FAILED_COUNT + 1))
		FAILED_LIBS+=("${lib}")
	fi
done

echo ""
print_info "Individual library compilation results:"
echo "  Successful: ${COMPILED_COUNT}"
echo "  Failed: ${FAILED_COUNT}"

if [ ${FAILED_COUNT} -gt 0 ]; then
	echo "  Failed libraries: ${FAILED_LIBS[*]}"
fi

# Test 2: Compile master library (all libraries combined)
print_header "Test 2: Compiling Master Library"

master_manifest="${LIB_DIR}/master_manifest.txt"
master_output="${LIB_DIR}/_compiled.sh"

if [ ! -f "${master_manifest}" ]; then
	print_error "Master manifest not found: ${master_manifest}"
	print_info "Skipping master compilation test"
else
	print_info "Compiling master library from: ${master_manifest}"

	if loader_compile_master "${LIB_DIR}" "${master_manifest}" "${master_output}" >/dev/null 2>&1; then
		# Verify the compiled file
		if [ -f "${master_output}" ] && [ -s "${master_output}" ]; then
			# Test syntax
			if bash -n "${master_output}" 2>/dev/null; then
				print_success "Master compilation successful → _compiled.sh ($(wc -l <"${master_output}") lines)"

				# Count functions
				func_count=$(grep -c "^# === .*/.* ===" "${master_output}" || true)
				print_info "Contains ${func_count} functions"
			else
				print_error "Master compilation has syntax errors"
				bash -n "${master_output}"
			fi
		else
			print_error "Master compilation produced empty output"
		fi
	else
		print_error "Master compilation failed"
	fi
fi

# Test 3: Compare loading times (if compilations succeeded)
print_header "Test 3: Performance Comparison"

if [ ${COMPILED_COUNT} -gt 0 ]; then
	print_info "Testing load time for compiled vs non-compiled libraries"

	# Test a few representative libraries
	TEST_LIBS=("ui" "log" "platform")

	for lib in "${TEST_LIBS[@]}"; do
		if [ -f "${LIB_DIR}/${lib}/_compiled.sh" ]; then
			echo ""
			echo "Library: ${lib}"

			# Time compiled version
			compiled_time=$( (time bash -c ". ${LIB_DIR}/${lib}/_compiled.sh" 2>&1) 2>&1 | grep real | awk '{print $2}')
			echo "  Compiled:     ${compiled_time}"

			# Time non-compiled version (load all functions)
			# cspell:ignore noncompiled
			noncompiled_time=$( (time bash -c ". ${LIB_DIR}/_loader.sh && load_${lib} '*' 2>/dev/null" 2>&1) 2>&1 | grep real | awk '{print $2}')
			echo "  Non-compiled: ${noncompiled_time}"
		fi
	done
else
	print_info "Skipping performance tests (no successful compilations)"
fi

# Test 4: Verify compiled file structure
print_header "Test 4: Verifying Compiled File Structure"

if [ -f "${LIB_DIR}/ui/_compiled.sh" ]; then
	output="${LIB_DIR}/ui/_compiled.sh"
	print_info "Analyzing structure of ui/_compiled.sh"

	# Check for header
	if head -5 "${output}" | grep -q "Compiled library"; then
		print_success "Has proper header"
	else
		print_error "Missing proper header"
	fi

	# Check for timestamp
	if grep -q "Generated:" "${output}"; then
		timestamp=$(grep "Generated:" "${output}" | head -1)
		print_success "Has timestamp: ${timestamp}"
	else
		print_error "Missing timestamp"
	fi

	# Check for function separators
	func_count=$(grep -c "^# === Function:" "${output}" || true)
	print_info "Contains ${func_count} function separators"

	# Check no shebangs in middle of file
	shebang_count=$(grep -c "^#!/" "${output}" || true)
	if [ "${shebang_count}" -eq 1 ]; then
		print_success "Only one shebang (at top)"
	else
		print_error "Found ${shebang_count} shebangs (should be 1)"
	fi
fi

# Summary
print_header "Summary & Recommendations"

echo "Compilation Test Results:"
echo "  Individual libraries compiled: ${COMPILED_COUNT}/${#LIBRARIES[@]}"
echo "  Failed compilations: ${FAILED_COUNT}"
echo ""

if [ -f "${master_output}" ]; then
	echo "Master compilation: SUCCESS"
	master_size=$(wc -l <"${master_output}")
	echo "  Master file: _compiled.sh (${master_size} lines)"
else
	echo "Master compilation: SKIPPED or FAILED"
fi

echo ""
echo "Compiled file locations:"
echo "  Individual libraries: <library>/_compiled.sh"
echo "  Master compilation:   _compiled.sh"
echo ""

echo "Recommendations:"
echo ""

if [ ${FAILED_COUNT} -eq 0 ] && [ -f "${master_output}" ]; then
	echo "1. ✓ All libraries compiled successfully"
	echo "2. ✓ Master compilation works"
	echo ""
	echo "RECOMMENDATION: Main script COULD use compiled versions for:"
	echo "  - Production deployments (faster startup)"
	echo "  - Single-file distribution"
	echo "  - Embedded systems with slow I/O"
	echo ""
	echo "Main script SHOULD use non-compiled loaders for:"
	echo "  - Development (easier debugging)"
	echo "  - Dynamic environments (selective loading)"
	echo "  - Maintenance (easier updates)"
	echo ""
	echo "SUGGESTED APPROACH:"
	echo "  - Default: Use non-compiled loaders (current approach)"
	echo "  - Optional: Provide 'make install' target that creates compiled version"
	echo "  - Optional: Environment variable to switch: GITID_USE_COMPILED=1"
else
	echo "⚠ Some compilations failed. Fix issues before using compiled versions."
	echo ""
	echo "RECOMMENDATION: Continue using non-compiled loaders until all issues resolved"
fi

echo ""

# Exit with appropriate code
if [ ${FAILED_COUNT} -gt 0 ]; then
	exit 1
else
	exit 0
fi
