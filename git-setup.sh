#!/bin/sh
# git-setup.sh - Multi-Identity Git & SSH Setup
# POSIX-compliant shell script
# Supports multiple GitHub accounts with separate SSH keys and conditional git configs
#
# Usage: ./git-setup.sh [OPTIONS]
#   --help, -h        Show this help message
#   --wizard          Interactive setup wizard for new identities
#   --install         Install required dependencies (git, ssh, curl)
#   --dry-run         Show what would be done without making changes
#   --restore         Restore from most recent backup
#   --list            List current SSH identities
#   --test            Test all configured GitHub connections
#   --add             Add a new identity without full reconfiguration
#   --remove          Remove an existing identity
#   --rotate          Rotate (regenerate) key for an existing identity
#   --verify          Verify GitHub username for each configured token
#   --diagnose        Run diagnostics on current setup
#   --status          Quick status dashboard
#   --copy-key        Copy a public key to clipboard
#   --fix-remotes     Migrate existing repos to use correct SSH hosts
#   --fix-permissions Fix SSH file permissions
#   --fix-connections Re-upload SSH keys for failed GitHub connections (uses saved PATs)
#   --export          Export identity configuration for backup
#   --import          Import identity configuration from backup
#   --which           Show which identity would be used in current directory
#   --cleanup         Clean up orphaned gitconfig includes
#   --check-network   Check if network is available
#   --edit            Edit name, folder, or email for an existing identity

set -eu

# ═══════════════════════════════════════════════════════════════════════════════
# CONFIGURATION - Script-local variables used by library modules
# ═══════════════════════════════════════════════════════════════════════════════

# Directory paths
GIT_SETUP_SSH_DIR="${HOME}/.ssh"
GIT_SETUP_SSH_CONFIG="${GIT_SETUP_SSH_DIR}/config"
GIT_SETUP_GIT_CONFIG="${HOME}/.gitconfig"
GIT_SETUP_BACKUP_DIR="${GIT_SETUP_SSH_DIR}/.backups"
GIT_SETUP_STATE_FILE="${GIT_SETUP_SSH_DIR}/.git-ssh-identities.json"

# ENV file location - uses GIT_IDENTITIES_CONFIG_DIR if set, otherwise XDG, fallback to ~/.config/git-ssh-identities
if [ -n "${GIT_IDENTITIES_CONFIG_DIR-}" ]; then
	GIT_SETUP_ENV_FILE="${GIT_IDENTITIES_CONFIG_DIR}/.env"
elif [ -n "${XDG_CONFIG_HOME-}" ]; then
	GIT_SETUP_ENV_FILE="${XDG_CONFIG_HOME}/git-ssh-identities/.env"
else
	GIT_SETUP_ENV_FILE="${HOME}/.config/git-ssh-identities/.env"
fi
if [ ! -f "${GIT_SETUP_ENV_FILE}" ]; then
	GIT_SETUP_ENV_FILE="${GIT_IDENTITIES_CONFIG_DIR:-${HOME}/.config/git-ssh-identities}/.env"
fi

# Logging
LOG_DIR="${HOME}/logs/git-ssh-identities"
GIT_SETUP_LOG_FILE="${LOG_DIR}/git-setup.log"

# Script options
GIT_SETUP_DRY_RUN=false

# Color detection
GIT_SETUP_USE_COLOR=true
if [ ! -t 1 ] || [ "${TERM:-dumb}" = "dumb" ]; then
	GIT_SETUP_USE_COLOR=false
fi

# Temp files list (colon-separated for POSIX)
_GS_TEMP_FILES=""

# ═══════════════════════════════════════════════════════════════════════════════
# SOURCE COMPILED LIBRARY
# ═══════════════════════════════════════════════════════════════════════════════

# Get script directory for relative sourcing
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
# Debug: ensure we have a log from this run (repo path, writable from host)
printf '%s\n' "{\"event\":\"git-setup.sh:start\",\"script_dir\":\"${SCRIPT_DIR}\",\"argv\":\"$*\"}" >> "${SCRIPT_DIR}/debug-run.log" 2>/dev/null || true
LIB_DIR="${SCRIPT_DIR}/lib"
BUILD_DIR="${SCRIPT_DIR}/_build"
REBUILD_SCRIPT="${BUILD_DIR}/rebuild.sh"

# Source single compiled library (all 140 functions with resolved dependencies)
COMPILED_LIB="${LIB_DIR}/git-lib.compiled.sh"
if [ -f "${COMPILED_LIB}" ]; then
	. "${COMPILED_LIB}"
else
	echo "[ERROR] Compiled library not found: ${COMPILED_LIB}" >&2
	echo "Run: cd ${SCRIPT_DIR}/_build && ./compile-all.sh" >&2
	exit 1
fi

# Check if source files are newer than compiled library and prompt for rebuild
if ! _gs_load_and_check_rebuild "${COMPILED_LIB}" "${LIB_DIR}" "${REBUILD_SCRIPT}"; then
	exit 1
fi

# ═══════════════════════════════════════════════════════════════════════════════
# INITIALIZATION
# ═══════════════════════════════════════════════════════════════════════════════

# Check for --install flag early (before required command check)
_early_install_mode=false
for arg in "$@"; do
	if [ "${arg}" = "--install" ]; then
		_early_install_mode=true
		break
	fi
done

# Skip command check if --install mode (we'll handle missing deps there)
if [ "${_early_install_mode}" = "false" ]; then
	_gs_check_required_commands
fi

# Trap for cleanup on exit/interrupt
trap '_gs_cleanup_temp_files' EXIT INT TERM

# Ensure directories exist
_gs_ensure_directories

# Initialize ENV file
if ! _gs_init_env_file "${GIT_SETUP_ENV_FILE}"; then
	echo "[ERROR] Failed to initialize ENV file: ${GIT_SETUP_ENV_FILE}" >&2
	exit 1
fi

# ═══════════════════════════════════════════════════════════════════════════════
# ARGUMENT PARSING
# ═══════════════════════════════════════════════════════════════════════════════

# Mode flag
mode=""

while [ $# -gt 0 ]; do
	case "$1" in
	--help | -h)
		mode="help"
		shift
		;;
	--dry-run)
		GIT_SETUP_DRY_RUN=true
		shift
		;;
	--restore)
		mode="restore"
		shift
		;;
	--list)
		mode="list"
		shift
		;;
	--test)
		mode="test"
		shift
		;;
	--add)
		mode="add"
		shift
		;;
	--remove)
		mode="remove"
		shift
		;;
	--rotate)
		mode="rotate"
		shift
		;;
	--verify)
		mode="verify"
		shift
		;;
	--diagnose)
		mode="diagnose"
		shift
		;;
	--status)
		mode="status"
		shift
		;;
	--copy-key)
		mode="copy-key"
		shift
		;;
	--fix-remotes)
		mode="fix-remotes"
		shift
		;;
	--fix-permissions)
		mode="fix-permissions"
		shift
		;;
	--fix-connections)
		mode="fix-connections"
		shift
		;;
	--cleanup)
		mode="cleanup"
		shift
		;;
	--export)
		mode="export"
		shift
		;;
	--import)
		mode="import"
		shift
		;;
	--which)
		mode="which"
		shift
		;;
	--wizard)
		mode="wizard"
		shift
		;;
	--install)
		mode="install"
		shift
		;;
	--check-network)
		mode="check-network"
		shift
		;;
	--edit)
		mode="edit"
		shift
		;;
	*)
		_gs_print_error "Unknown option: $1"
		_gs_show_help
		exit 1
		;;
	esac
done

# ═══════════════════════════════════════════════════════════════════════════════
# MODE DISPATCH
# ═══════════════════════════════════════════════════════════════════════════════

case "${mode}" in
help)
	_gs_show_help
	exit 0
	;;
restore)
	_gs_restore_latest_backup
	exit $?
	;;
list)
	_gs_list_identities
	exit $?
	;;
test)
	_gs_test_all_connections
	exit $?
	;;
add)
	_gs_add_single_identity
	exit $?
	;;
remove)
	_gs_remove_single_identity
	exit $?
	;;
rotate)
	_gs_rotate_identity_key
	exit $?
	;;
verify)
	_gs_verify_github_tokens
	exit $?
	;;
diagnose)
	_gs_run_diagnostics
	exit $?
	;;
status)
	_gs_show_status_dashboard
	exit $?
	;;
copy-key)
	_gs_copy_key_to_clipboard
	exit $?
	;;
fix-remotes)
	_gs_fix_remotes
	exit $?
	;;
fix-permissions)
	_gs_fix_permissions
	exit $?
	;;
fix-connections)
	_gs_fix_failed_connections
	exit $?
	;;
cleanup)
	_gs_cleanup_orphaned_includes
	exit $?
	;;
export)
	_gs_export_config
	exit $?
	;;
import)
	_gs_import_config
	exit $?
	;;
which)
	_gs_which_identity
	exit $?
	;;
wizard)
	_gs_run_wizard
	exit $?
	;;
install)
	_gs_install_dependencies
	exit $?
	;;
check-network)
	if _gs_check_network; then
		_gs_print_success "Network is available"
		exit 0
	else
		_gs_print_error "Network is not available"
		exit 1
	fi
	;;
edit)
	_gs_edit_identity
	exit $?
	;;
*)
	# No args: show banner first, then auto-fix, status, diagnostics, then wizard or help
	_gs_print_header "Git & SSH Multi-Identity Setup"
	printf '\n'
	GIT_SETUP_ENSURE_SSH_QUIET=true _gs_ensure_ssh_agent 2>/dev/null || true
	_gs_fix_permissions >/dev/null 2>&1 || true
	_gs_show_status_dashboard
	printf '\n'
	set +e
	_gs_run_diagnostics
	_diag_ok=$?
	set -e
	_has_identities="false"
	if [ -f "${GIT_SETUP_STATE_FILE}" ] && [ -s "${GIT_SETUP_STATE_FILE}" ]; then
		_has_identities="true"
	fi
	if [ "${_has_identities}" = "true" ] && [ "${_diag_ok}" -eq 0 ]; then
		printf '\n'
		_gs_show_help
		exit 0
	fi
	# Not perfectly configured: run wizard (skip duplicate banner; we already showed it)
	printf '\n'
	GIT_SETUP_WIZARD_SKIP_HEADER=1 _gs_run_wizard
	exit $?
	;;
esac
