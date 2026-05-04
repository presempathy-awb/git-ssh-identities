# Git-Setup Installer Test Suite

Comprehensive test suite for the git-setup installer system, providing full coverage of all library functions with real-world scenarios and error handling.

## Overview

This test suite validates the POSIX-compliant shell functions used in the git-setup installer. Tests cover:

- **String manipulation** - Path parsing, case conversion, extension handling
- **List operations** - POSIX-compatible list management using colon-separated values
- **Logging** - File-based logging with multiple severity levels
- **Platform detection** - OS and package manager identification
- **Cross-platform sed** - GNU/BSD compatible text manipulation
- **File operations** - Network checking, temp file management, stat operations
- **UI functions** - Colored output, print functions, clipboard integration

## Test Framework

### Architecture

The test suite uses a custom POSIX-compliant test framework ([`test_helpers.sh`](test_helpers.sh:1)) that provides:

```sh
# Test organization
test_suite "suite_name"
test_case "test_name"
test_setup    # Creates isolated temp directory
test_teardown # Cleans up after each test

# Assertions
assert_equals expected actual message
assert_not_equals expected actual message
assert_true condition message
assert_false condition message
assert_success command message
assert_failure command message
assert_contains haystack needle message
assert_file_exists file message
assert_empty value message

# Utilities
create_test_file filename content
capture_output command
mock_command cmd_name output exit_code

# Reporting
test_summary  # Colored output, exit code based on results
```

### Key Features

1. **Test Isolation** - Each test runs in its own temporary directory
2. **Colored Output** - Green/red test results for easy scanning
3. **Mocking Support** - Override commands for testing error conditions
4. **Comprehensive Assertions** - 9 different assertion types
5. **Detailed Reporting** - Pass/fail counts, timing, failure details

## Test Files

### Utility Libraries

#### [`test_string.sh`](test_string.sh:1)

Tests string manipulation functions (238 lines, 24 test cases):

- **basename**: Path parsing, trailing slashes, edge cases
- **dirname**: Directory extraction, root paths
- **get_ext**: Extension extraction, multiple dots, hidden files
- **remove_ext**: Extension removal
- **to_lower/to_upper**: Case conversion
- **Integration tests**: Full path manipulation workflows

```sh
# Example test
test_case "basename removes directory path"
test_setup
result=$(_gs_basename "/path/to/file.txt")
assert_equals "file.txt" "${result}" "Should extract filename"
test_teardown
```

#### [`test_list.sh`](test_list.sh:1)

Tests POSIX list operations (186 lines, 17 test cases):

- **list_add**: Creating and appending to colon-separated lists
- **list_contains**: Item existence checking
- **list_count**: Counting items including empty lists
- **list_iterate**: Processing all items with callbacks
- **Integration tests**: Build-query-iterate workflows

```sh
# Colon-separated lists (POSIX arrays alternative)
list=$(_gs_list_add "" "item1")
list=$(_gs_list_add "${list}" "item2")
# list="item1:item2"
```

#### [`test_log.sh`](test_log.sh:1)

Tests logging functionality (285 lines, 27 test cases):

- **log**: Core logging with timestamps and levels
- **log_info/log_warn/log_error**: Level-specific wrappers
- **Error handling**: Permission denied, missing log file
- **Integration tests**: Multi-level logging, file rotation

```sh
# Logs go to GIT_SETUP_LOG_FILE with timestamps
_gs_log_info "Operation started"
# [2026-01-30 03:00:00] [INFO] Operation started
```

#### [`test_platform.sh`](test_platform.sh:1)

Tests platform detection (413 lines, 38 test cases):

- **is_macos/is_linux/is_bsd**: OS detection predicates
- **detect_os**: Detailed OS identification (debian, ubuntu, fedora, etc.)
- **get_package_manager**: Package manager detection (apt, dnf, pacman, brew, etc.)
- **has_sudo**: Root/sudo privilege checking
- **Integration tests**: Cross-validation of detection methods

```sh
os_type=$(_gs_detect_os)  # "ubuntu", "macos", "fedora", etc.
pkg_mgr=$(_gs_get_package_manager)  # "apt", "brew", "dnf", etc.
```

#### [`test_sed.sh`](test_sed.sh:1)

Tests cross-platform sed operations (439 lines, 41 test cases):

- **has_gnu_sed**: GNU vs BSD sed detection
- **sed_inplace**: In-place file editing (GNU/BSD compatible)
- **sed_delete**: Line deletion with pattern matching
- **sed_delete_block**: Multi-line block deletion
- **Integration tests**: Configuration file management, idempotency

```sh
# Works on both GNU and BSD sed
_gs_sed_inplace "s/old/new/" "$file"
_gs_sed_delete "^# comment" "$file"
_gs_sed_delete_block "/BEGIN/" "/END/" "$file"
```

#### [`test_file.sh`](test_file.sh:1)

Tests file operations (429 lines, 43 test cases):

- **has_gnu_stat**: GNU vs BSD stat detection
- **get_file_mtime/get_file_mtime_human**: Modification time extraction
- **get_file_perms**: Octal permission extraction (600, 644, 755)
- **timeout**: Command timeout wrapper
- **check_network**: Internet connectivity testing
- **mktemp_tracked/cleanup_temp_files**: Temporary file lifecycle management
- **Integration tests**: Temp file workflows, SSH permission checking

```sh
perms=$(_gs_get_file_perms ~/.ssh/id_rsa)  # "600"
tmp_file=$(_gs_mktemp_tracked)  # Creates and tracks temp file
# ... use temp file ...
_gs_cleanup_temp_files  # Cleans up all tracked files
```

#### [`test_ui.sh`](test_ui.sh:1)

Tests UI and output functions (589 lines, 48 test cases):

- **Color constants**: ANSI escape sequence definitions
- **print_header/print_info/print_success/print_warn/print_error**: Formatted output
- **print_dry/print_debug**: Special-purpose output
- **get_clipboard_cmd/copy_to_clipboard**: Clipboard integration
- **Color mode**: Tests with color enabled and disabled
- **stderr handling**: Error output to stderr
- **Integration tests**: All print functions together, color toggling

```sh
_gs_print_header "Section Title"   # ════ Section Title ════
_gs_print_success "Done!"           # ✓ Done!
_gs_print_error "Failed"            # ✗ Failed (to stderr)
echo "text" | _gs_copy_to_clipboard # Cross-platform clipboard
```

#### [`test_git.sh`](test_git.sh)

Tests git signing helpers (isolated with `HOME` to a temp dir):

- **ensure_global_gpg_format_ssh**: Sets `gpg.format` to `ssh` when unset; does not overwrite when already set
- **show_signing_format_status**: Ensures format then prints one "Git signing format" line (success when ssh)

```sh
# Uses HOME="${TEST_TEMP_DIR}" so git config --global writes to temp
_gs_ensure_global_gpg_format_ssh
val=$(HOME="${TEST_TEMP_DIR}" git config --global gpg.format)
assert_equals "ssh" "${val}" "gpg.format should be ssh"
```

### Coverage Summary

| Library   | Test File        | Test Cases | Lines     | Status           |
| --------- | ---------------- | ---------- | --------- | ---------------- |
| string    | test_string.sh   | 24         | 238       | ✅ Complete      |
| list      | test_list.sh     | 17         | 186       | ✅ Complete      |
| log       | test_log.sh      | 27         | 285       | ✅ Complete      |
| platform  | test_platform.sh | 38         | 413       | ✅ Complete      |
| sed       | test_sed.sh      | 41         | 439       | ✅ Complete      |
| file      | test_file.sh     | 43         | 429       | ✅ Complete      |
| ui        | test_ui.sh       | 48         | 589       | ✅ Complete      |
| git       | test_git.sh       | 6          | ~120      | ✅ Signing helpers |
| **Total** | **8 files**       | **244**    | **~2,699** | **✅ Core + git** |

Additional libraries with tests:

- `git` - Git configuration and signing helpers (`test_git.sh`): ensure_global_gpg_format_ssh, show_signing_format_status

Additional libraries that would benefit from similar testing:

- `backup` - Backup/restore operations
- `github` - GitHub API integration
- `ssh` - SSH key and config management
- `wizard` - Interactive setup workflow
- `modes` - Command-line mode handlers
- `install` - Dependency installation
- `core` - Additional core utilities
- `_loader` - Library loading framework
- `_build` - Build and compilation scripts

## Running Tests

### Run All Tests

```sh
cd installers/git/tests
./run_all_tests.sh
```

Output:

```text
════════════════════════════════════════════════════════════════
  Git-Setup Installer Test Suite
════════════════════════════════════════════════════════════════

▶ Running: test_string.sh
  ✓ PASS test_string.sh (2.34s)

▶ Running: test_list.sh
  ✓ PASS test_list.sh (1.87s)

...

════════════════════════════════════════════════════════════════
  Test Summary
════════════════════════════════════════════════════════════════

Total test files:    7
Passed:              7
Failed:              0
Total time:          15s

Success rate:        100%

✓ All tests passed!
```

### Run Individual Test File

```sh
cd installers/git/tests
./test_string.sh
```

### Run Specific Test Suite

Tests are organized into suites within each file. Use grep to filter:

```sh
./test_string.sh 2>&1 | grep -A 20 "Test Suite: _gs_basename"
```

## Writing New Tests

### Basic Test Structure

```sh
#!/bin/sh
# test_mylib.sh - Tests for mylib functions

# Load framework
TEST_DIR="$(cd "$(dirname "$0")" && pwd)"
. "${TEST_DIR}/test_helpers.sh"

# Load functions to test
LIB_DIR="${TEST_DIR}/../lib/mylib"
. "${LIB_DIR}/my_function.sh"

# Create test suite
test_suite "my_function"

# Write test cases
test_case "my_function does something"
test_setup
result=$(my_function "input")
assert_equals "expected" "${result}" "Should produce expected output"
test_teardown

# More test cases...

# Generate report
test_summary
```

### Test Case Template

```sh
test_case "descriptive test name"
test_setup  # Creates TEST_TEMP_DIR
# Arrange
test_file="${TEST_TEMP_DIR}/test.txt"
echo "content" > "${test_file}"

# Act
result=$(function_under_test "${test_file}")

# Assert
assert_equals "expected" "${result}" "Should return expected value"
test_teardown  # Cleans up TEST_TEMP_DIR
```

### Best Practices

1. **Test Isolation**: Use `test_setup`/`test_teardown` for clean state
2. **Descriptive Names**: Test case names should describe expected behavior
3. **Single Assertion Focus**: Each test should verify one specific behavior
4. **Error Cases**: Test both success and failure paths
5. **Edge Cases**: Test empty inputs, special characters, boundary conditions
6. **Integration Tests**: Include end-to-end workflow tests
7. **Cleanup**: Always clean up resources (files, environment variables)

### Assertion Guidelines

```sh
# Equality
assert_equals "expected" "${actual}" "message"
assert_not_equals "unexpected" "${actual}" "message"

# Boolean
assert_true "[ -f '${file}' ]" "File should exist"
assert_false "[ -z '${var}' ]" "Variable should not be empty"

# Exit codes
assert_success "command arg" "Command should succeed"
assert_failure "command arg" "Command should fail"

# Content
assert_contains "${haystack}" "needle" "Should contain substring"
assert_file_exists "${file}" "File should exist"
assert_empty "${var}" "Variable should be empty"
```

## Test Coverage Goals

### Current Coverage (Core Utilities)

- ✅ **String operations**: 24 tests covering all functions
- ✅ **List operations**: 17 tests covering all functions
- ✅ **Logging**: 27 tests covering all levels and error conditions
- ✅ **Platform detection**: 38 tests covering OS/package manager detection
- ✅ **Sed operations**: 41 tests covering GNU/BSD compatibility
- ✅ **File operations**: 43 tests covering stat, network, temp files
- ✅ **UI functions**: 48 tests covering all print functions and clipboard

### Recommended Additional Coverage

- ⏳ **Backup operations**: Create/restore backups, timestamp handling
- ⏳ **Git configuration**: Conditional includes, identity management
- ⏳ **GitHub API**: Token verification, key upload, error handling
- ⏳ **SSH management**: Key generation, config management, permissions
- ⏳ **Wizard workflow**: Interactive prompts, validation, state management
- ⏳ **Mode handlers**: --list, --add, --remove, --switch commands
- ⏳ **Dependency installation**: Cross-platform package installation
- ⏳ **Loader framework**: Function loading, dependency resolution
- ⏳ **Build scripts**: Compilation, optimization, validation

## CI/CD Integration

### GitHub Actions Example

```yaml
name: Tests

on: [push, pull_request]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - name: Run tests
        run: |
          cd installers/git/tests
          chmod +x run_all_tests.sh
          ./run_all_tests.sh
```

### Exit Codes

- **0**: All tests passed
- **1**: One or more tests failed

## Debugging Tests

### Verbose Output

```sh
# Run with shell tracing
sh -x ./test_string.sh

# Show only failures
./test_string.sh 2>&1 | grep -E "(FAIL|✗)"
```

### Inspect Test Environment

```sh
# Check temp directory after test
test_case "my test"
test_setup
echo "DEBUG: TEST_TEMP_DIR=${TEST_TEMP_DIR}"
ls -la "${TEST_TEMP_DIR}"
# ... test code ...
# Don't call test_teardown to preserve temp dir
```

### Common Issues

1. **POSIX Compatibility**: Avoid bash-isms (use `[ ]` not `[[ ]]`, avoid arrays)
2. **Temporary Files**: Always use `TEST_TEMP_DIR`, never `/tmp` directly
3. **Environment Isolation**: Tests should not depend on external state
4. **Cleanup**: Failed tests should still clean up resources
5. **Exit Codes**: Check command exit codes with `$?` or assertions

## Performance

Test execution times (approximate):

- **test_string.sh**: ~2-3 seconds
- **test_list.sh**: ~1-2 seconds
- **test_log.sh**: ~3-4 seconds (includes sleep delays)
- **test_platform.sh**: ~2-3 seconds
- **test_sed.sh**: ~3-4 seconds (file I/O heavy)
- **test_file.sh**: ~4-5 seconds (network checks, sleeps)
- **test_ui.sh**: ~2-3 seconds

**Total**: ~15-20 seconds for all tests

## Contributing

When adding new functions to the installer:

1. Write tests first (TDD approach)
2. Cover normal operation and error cases
3. Test cross-platform compatibility (GNU/BSD, Linux/macOS)
4. Include integration tests for workflows
5. Update this README with test coverage information
6. Ensure `run_all_tests.sh` includes your test file

## See Also

- [`test_helpers.sh`](test_helpers.sh:1) - Test framework implementation
- [`run_all_tests.sh`](run_all_tests.sh:1) - Main test runner
- [`../lib/`](../lib/) - Library functions being tested
- [`../README.md`](../README.md) - Main installer documentation
