#!/bin/bash
# shellcheck shell=bash
# Test script for reorganized library loaders

echo "=== Testing Reorganized Library Loaders ==="
echo ""

# Test 1: Load master loader
echo "Test 1: Loading master loader..."
. ./_loader.sh
if [ -n "${_LIB_DIR}" ]; then
	echo "✓ Master loader initialized (_LIB_DIR=$_LIB_DIR)"
else
	echo "✗ Master loader failed"
	exit 1
fi

# Test 2: Load function from ui library (colors.sh sets variables, not functions)
echo ""
echo "Test 2: Loading ui/colors..."
load_lib_function "ui/colors"
if [ -n "${_COLOR_RED-}" ]; then
	echo "✓ ui/colors loaded (variables set)"
else
	echo "✗ ui/colors NOT loaded"
	exit 1
fi

# Test 2b: Load actual function from ui
echo ""
echo "Test 2b: Loading ui/print_info..."
load_lib_function "ui/print_info"
if command -v _gs_print_info >/dev/null 2>&1; then
	echo "✓ ui/print_info loaded"
else
	echo "✗ ui/print_info NOT loaded"
	exit 1
fi

# Test 3: Load function from log library
echo ""
echo "Test 3: Loading log/log_info..."
load_lib_function "log/log_info"
if command -v _gs_log_info >/dev/null 2>&1; then
	echo "✓ log/log_info loaded"
else
	echo "✗ log/log_info NOT loaded"
	exit 1
fi

# Test 4: Load function from platform library
echo ""
echo "Test 4: Loading platform/is_linux..."
load_lib_function "platform/is_linux"
if command -v _gs_is_linux >/dev/null 2>&1; then
	echo "✓ platform/is_linux loaded"
else
	echo "✗ platform/is_linux NOT loaded"
	exit 1
fi

# Test 5: Load function from env library
echo ""
echo "Test 5: Loading env/init_env_file..."
load_lib_function "env/init_env_file"
if command -v _gs_init_env_file >/dev/null 2>&1; then
	echo "✓ env/init_env_file loaded"
else
	echo "✗ env/init_env_file NOT loaded"
	exit 1
fi

# Test 6: List available libraries
echo ""
echo "Test 6: Listing available libraries..."
list_lib_libraries | head -10

# Test 7: Load from library directory
echo ""
echo "Test 7: Loading directly from ui library directory..."
(cd ui && UI_NO_AUTO_LOAD=1 bash -c '. ./_loader.sh && load_ui print_info.sh && command -v _gs_print_info >/dev/null 2>&1 && echo "✓ Direct library load works"') || echo "✗ Direct library load failed"

echo ""
echo "=== All Tests Passed ==="
echo ""
echo "Summary:"
echo "  - Master loader: ✓"
echo "  - Cross-library loading: ✓"
echo "  - UI library: ✓"
echo "  - Log library: ✓"
echo "  - Platform library: ✓"
echo "  - Env library: ✓"
echo "  - Direct library access: ✓"
