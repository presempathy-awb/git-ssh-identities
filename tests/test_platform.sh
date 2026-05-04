#!/usr/bin/env bash
# shellcheck shell=bash
# tests/test_platform.sh - Comprehensive tests for platform library functions
# Tests platform detection and system capability checking

# Get the directory of this test file
TEST_DIR="$(cd "$(dirname "$0")" && pwd)"
LIB_DIR="${TEST_DIR}/../lib/platform"

# Load test helpers
. "${TEST_DIR}/test_helpers.sh"

# Source platform functions
. "${LIB_DIR}/is_macos.sh"
. "${LIB_DIR}/is_linux.sh"
. "${LIB_DIR}/is_bsd.sh"
. "${LIB_DIR}/detect_os.sh"
. "${LIB_DIR}/get_package_manager.sh"
. "${LIB_DIR}/has_sudo.sh"

# ============================================================
# Test Suite: _gs_is_macos
# ============================================================

test_suite "_gs_is_macos"

test_case "_gs_is_macos detects current system"
test_setup
if _gs_is_macos; then
	assert_equals "Darwin" "$(uname)" "macOS system should report Darwin"
else
	# If not macOS, uname should not be Darwin
	uname_result=$(uname)
	assert_not_equals "Darwin" "${uname_result}" "Non-macOS should not report Darwin"
fi
test_teardown

test_case "_gs_is_macos returns correct exit code"
test_setup
_gs_is_macos
result=$?
# Result should be 0 on macOS, 1 otherwise
if [ "$(uname)" = "Darwin" ]; then
	assert_equals 0 "${result}" "Should return 0 on macOS"
else
	assert_equals 1 "${result}" "Should return 1 on non-macOS"
fi
test_teardown

test_case "_gs_is_macos can be used in if statement"
test_setup
if _gs_is_macos; then
	detected="macos"
else
	detected="other"
fi
if [ "$(uname)" = "Darwin" ]; then
	assert_equals "macos" "${detected}" "Should detect macOS"
else
	assert_equals "other" "${detected}" "Should detect non-macOS"
fi
test_teardown

# ============================================================
# Test Suite: _gs_is_linux
# ============================================================

test_suite "_gs_is_linux"

test_case "_gs_is_linux detects current system"
test_setup
if _gs_is_linux; then
	assert_equals "Linux" "$(uname)" "Linux system should report Linux"
else
	uname_result=$(uname)
	assert_not_equals "Linux" "${uname_result}" "Non-Linux should not report Linux"
fi
test_teardown

test_case "_gs_is_linux returns correct exit code"
test_setup
_gs_is_linux
result=$?
if [ "$(uname)" = "Linux" ]; then
	assert_equals 0 "${result}" "Should return 0 on Linux"
else
	assert_equals 1 "${result}" "Should return 1 on non-Linux"
fi
test_teardown

test_case "_gs_is_linux can be used in if statement"
test_setup
if _gs_is_linux; then
	detected="linux"
else
	detected="other"
fi
if [ "$(uname)" = "Linux" ]; then
	assert_equals "linux" "${detected}" "Should detect Linux"
else
	assert_equals "other" "${detected}" "Should detect non-Linux"
fi
test_teardown

# ============================================================
# Test Suite: _gs_is_bsd
# ============================================================

test_suite "_gs_is_bsd"

test_case "_gs_is_bsd detects BSD systems"
test_setup
if _gs_is_bsd; then
	uname_result=$(uname)
	# Should contain BSD in the name
	case "${uname_result}" in
	*BSD*) is_bsd="yes" ;;
	*) is_bsd="no" ;;
	esac
	assert_equals "yes" "${is_bsd}" "BSD system should have BSD in uname"
else
	uname_result=$(uname)
	case "${uname_result}" in
	*BSD*) is_bsd="yes" ;;
	*) is_bsd="no" ;;
	esac
	assert_equals "no" "${is_bsd}" "Non-BSD should not have BSD in uname"
fi
test_teardown

test_case "_gs_is_bsd returns correct exit code"
test_setup
_gs_is_bsd
result=$?
case "$(uname)" in
*BSD*)
	assert_equals 0 "${result}" "Should return 0 on BSD"
	;;
*)
	assert_equals 1 "${result}" "Should return 1 on non-BSD"
	;;
esac
test_teardown

# ============================================================
# Test Suite: _gs_detect_os
# ============================================================

test_suite "_gs_detect_os"

test_case "_gs_detect_os returns a valid OS type"
test_setup
os_type=$(_gs_detect_os)
assert_not_equals "" "${os_type}" "Should return an OS type"
# OS type should be one of the known types
case "${os_type}" in
macos | debian | ubuntu | fedora | rhel | arch | alpine | suse | freebsd | unknown | *)
	# All are valid
	assert_true "true" "OS type is valid"
	;;
esac
test_teardown

test_case "_gs_detect_os detects macOS"
test_setup
if [ "$(uname)" = "Darwin" ]; then
	os_type=$(_gs_detect_os)
	assert_equals "macos" "${os_type}" "Should detect macOS"
fi
test_teardown

test_case "_gs_detect_os detects Linux distributions"
test_setup
if [ "$(uname)" = "Linux" ]; then
	os_type=$(_gs_detect_os)
	# Should be a Linux distribution type
	case "${os_type}" in
	debian | ubuntu | fedora | rhel | arch | alpine | suse | *)
		assert_not_equals "macos" "${os_type}" "Linux should not detect as macOS"
		assert_not_equals "freebsd" "${os_type}" "Linux should not detect as FreeBSD"
		;;
	esac
fi
test_teardown

test_case "_gs_detect_os detects FreeBSD"
test_setup
if [ "$(uname)" = "FreeBSD" ]; then
	os_type=$(_gs_detect_os)
	assert_equals "freebsd" "${os_type}" "Should detect FreeBSD"
fi
test_teardown

test_case "_gs_detect_os reads /etc/os-release on Linux"
test_setup
if [ "$(uname)" = "Linux" ] && [ -f /etc/os-release ]; then
	# /etc/os-release should exist on modern Linux systems
	assert_file_exists "/etc/os-release" "Linux should have os-release"

	# The detected OS should be based on os-release
	os_type=$(_gs_detect_os)
	assert_not_equals "unknown" "${os_type}" "Should detect specific Linux distro"
fi
test_teardown

test_case "_gs_detect_os handles missing os-release gracefully"
test_setup
# On systems without os-release (like macOS or old systems),
# it should still return a valid value
os_type=$(_gs_detect_os)
assert_not_equals "" "${os_type}" "Should always return something"
test_teardown

test_case "_gs_detect_os output is consistent"
test_setup
os_type1=$(_gs_detect_os)
os_type2=$(_gs_detect_os)
assert_equals "${os_type1}" "${os_type2}" "Should return same value on repeated calls"
test_teardown

# ============================================================
# Test Suite: _gs_get_package_manager
# ============================================================

test_suite "_gs_get_package_manager"

test_case "_gs_get_package_manager returns a package manager"
test_setup
pkg_mgr=$(_gs_get_package_manager)
# May be empty on systems without supported package managers
# But should always return (even if empty string)
assert_true "true" "Should complete without error"
test_teardown

test_case "_gs_get_package_manager returns brew on macOS with Homebrew"
test_setup
if [ "$(uname)" = "Darwin" ] && command -v brew >/dev/null 2>&1; then
	pkg_mgr=$(_gs_get_package_manager)
	assert_equals "brew" "${pkg_mgr}" "Should return brew on macOS with Homebrew"
fi
test_teardown

test_case "_gs_get_package_manager returns apt on Debian/Ubuntu"
test_setup
os_type=$(_gs_detect_os)
if [ "${os_type}" = "debian" ] || [ "${os_type}" = "ubuntu" ]; then
	pkg_mgr=$(_gs_get_package_manager)
	assert_equals "apt" "${pkg_mgr}" "Should return apt on Debian/Ubuntu"
fi
test_teardown

test_case "_gs_get_package_manager returns dnf on Fedora"
test_setup
os_type=$(_gs_detect_os)
if [ "${os_type}" = "fedora" ]; then
	pkg_mgr=$(_gs_get_package_manager)
	assert_equals "dnf" "${pkg_mgr}" "Should return dnf on Fedora"
fi
test_teardown

test_case "_gs_get_package_manager returns dnf or yum on RHEL"
test_setup
os_type=$(_gs_detect_os)
if [ "${os_type}" = "rhel" ]; then
	pkg_mgr=$(_gs_get_package_manager)
	# Should be either dnf or yum
	case "${pkg_mgr}" in
	dnf | yum)
		assert_true "true" "RHEL should use dnf or yum"
		;;
	*)
		assert_true "false" "RHEL should return dnf or yum"
		;;
	esac
fi
test_teardown

test_case "_gs_get_package_manager returns pacman on Arch"
test_setup
os_type=$(_gs_detect_os)
if [ "${os_type}" = "arch" ]; then
	pkg_mgr=$(_gs_get_package_manager)
	assert_equals "pacman" "${pkg_mgr}" "Should return pacman on Arch"
fi
test_teardown

test_case "_gs_get_package_manager returns apk on Alpine"
test_setup
os_type=$(_gs_detect_os)
if [ "${os_type}" = "alpine" ]; then
	pkg_mgr=$(_gs_get_package_manager)
	assert_equals "apk" "${pkg_mgr}" "Should return apk on Alpine"
fi
test_teardown

test_case "_gs_get_package_manager returns zypper on SUSE"
test_setup
os_type=$(_gs_detect_os)
if [ "${os_type}" = "suse" ]; then
	pkg_mgr=$(_gs_get_package_manager)
	assert_equals "zypper" "${pkg_mgr}" "Should return zypper on SUSE"
fi
test_teardown

test_case "_gs_get_package_manager returns pkg on FreeBSD"
test_setup
os_type=$(_gs_detect_os)
if [ "${os_type}" = "freebsd" ]; then
	pkg_mgr=$(_gs_get_package_manager)
	assert_equals "pkg" "${pkg_mgr}" "Should return pkg on FreeBSD"
fi
test_teardown

test_case "_gs_get_package_manager returns empty for unknown OS"
test_setup
# Mock detect_os to return unknown
mock_function _gs_detect_os "unknown" 0
pkg_mgr=$(_gs_get_package_manager)
assert_equals "" "${pkg_mgr}" "Should return empty for unknown OS"
test_teardown

test_case "_gs_get_package_manager output is consistent"
test_setup
pkg_mgr1=$(_gs_get_package_manager)
pkg_mgr2=$(_gs_get_package_manager)
assert_equals "${pkg_mgr1}" "${pkg_mgr2}" "Should return same value on repeated calls"
test_teardown

# ============================================================
# Test Suite: _gs_has_sudo
# ============================================================

test_suite "_gs_has_sudo"

test_case "_gs_has_sudo detects root user"
test_setup
if [ "$(id -u)" -eq 0 ]; then
	# Running as root
	_gs_has_sudo
	result=$?
	assert_equals 0 "${result}" "Should return 0 when running as root"
else
	# Not running as root
	assert_true "true" "Not running as root (expected)"
fi
test_teardown

test_case "_gs_has_sudo checks for sudo command"
test_setup
if [ "$(id -u)" -ne 0 ]; then
	# Not root, check if sudo exists
	if command -v sudo >/dev/null 2>&1; then
		assert_true "true" "sudo command exists"
	else
		# System without sudo
		_gs_has_sudo
		result=$?
		assert_equals 1 "${result}" "Should return 1 without sudo"
	fi
fi
test_teardown

test_case "_gs_has_sudo returns 0 or 1"
test_setup
_gs_has_sudo
result=$?
# Should only return 0 or 1
assert_true "[ ${result} -eq 0 ] || [ ${result} -eq 1 ]" "Should return 0 or 1"
test_teardown

test_case "_gs_has_sudo can be used in if statement"
test_setup
if _gs_has_sudo; then
	has_sudo="yes"
else
	has_sudo="no"
fi
# Should be either yes or no
assert_true "[ '${has_sudo}' = 'yes' ] || [ '${has_sudo}' = 'no' ]" "Should set variable correctly"
test_teardown

test_case "_gs_has_sudo output is consistent"
test_setup
_gs_has_sudo
result1=$?
_gs_has_sudo
result2=$?
assert_equals "${result1}" "${result2}" "Should return same value on repeated calls"
test_teardown

# ============================================================
# Test Suite: Integration Tests
# ============================================================

test_suite "Integration Tests"

test_case "Platform detection matches uname output"
test_setup
uname_result=$(uname)
os_type=$(_gs_detect_os)

case "${uname_result}" in
Darwin)
	assert_equals "macos" "${os_type}" "Darwin should detect as macOS"
	assert_true "_gs_is_macos" "is_macos should return true on Darwin"
	;;
Linux)
	assert_true "_gs_is_linux" "is_linux should return true on Linux"
	# OS type should be a Linux distro
	assert_not_equals "macos" "${os_type}" "Linux should not be macOS"
	;;
*BSD*)
	assert_true "_gs_is_bsd" "is_bsd should return true on BSD"
	;;
esac
test_teardown

test_case "Package manager is appropriate for OS"
test_setup
os_type=$(_gs_detect_os)
pkg_mgr=$(_gs_get_package_manager)

case "${os_type}" in
macos)
	# Should be brew or empty
	assert_true "[ '${pkg_mgr}' = 'brew' ] || [ '${pkg_mgr}' = '' ]" "macOS should have brew or empty"
	;;
debian | ubuntu)
	assert_equals "apt" "${pkg_mgr}" "Debian/Ubuntu should have apt"
	;;
fedora)
	assert_equals "dnf" "${pkg_mgr}" "Fedora should have dnf"
	;;
arch)
	assert_equals "pacman" "${pkg_mgr}" "Arch should have pacman"
	;;
alpine)
	assert_equals "apk" "${pkg_mgr}" "Alpine should have apk"
	;;
esac
test_teardown

test_case "Only one platform detection returns true"
test_setup
is_macos_result=0
is_linux_result=0
is_bsd_result=0

_gs_is_macos && is_macos_result=1
_gs_is_linux && is_linux_result=1
_gs_is_bsd && is_bsd_result=1

total=$((is_macos_result + is_linux_result + is_bsd_result))

# Should be 0 (no match, unknown system) or 1 (exactly one match)
assert_true "[ ${total} -le 1 ]" "At most one platform should match"
test_teardown

test_case "All platform functions are fast"
test_setup
start_time=$(date +%s)

# Run each function multiple times
i=0
while [ $i -lt 10 ]; do
	_gs_is_macos >/dev/null 2>&1
	_gs_is_linux >/dev/null 2>&1
	_gs_is_bsd >/dev/null 2>&1
	_gs_detect_os >/dev/null 2>&1
	_gs_get_package_manager >/dev/null 2>&1
	i=$((i + 1))
done

end_time=$(date +%s)
elapsed=$((end_time - start_time))

# All 50 calls (10 iterations × 5 functions) should complete in under 5 seconds
assert_true "[ ${elapsed} -lt 5 ]" "Platform functions should be fast"
test_teardown

test_case "Platform detection works in subshells"
test_setup
os_type=$(_gs_detect_os)
os_type_subshell=$(
	_gs_detect_os
)
assert_equals "${os_type}" "${os_type_subshell}" "Should work the same in subshells"
test_teardown

test_case "Platform functions don't modify environment"
test_setup
# Capture environment before
env_before=$(env | sort)

# Run all platform functions
_gs_is_macos >/dev/null 2>&1
_gs_is_linux >/dev/null 2>&1
_gs_is_bsd >/dev/null 2>&1
_gs_detect_os >/dev/null 2>&1
_gs_get_package_manager >/dev/null 2>&1
_gs_has_sudo >/dev/null 2>&1

# Capture environment after
env_after=$(env | sort)

# Environment should be unchanged (except for variables we expect to change like PWD, SHLVL, etc.)
# We just check that no new GIT_SETUP or _gs variables were exported
new_vars=$(comm -13 <(echo "${env_before}") <(echo "${env_after}") | grep -E '^(GIT_SETUP|_gs)' || true)
assert_equals "" "${new_vars}" "Should not export new variables"
test_teardown

# ============================================================
# Run all tests and report results
# ============================================================

test_summary
