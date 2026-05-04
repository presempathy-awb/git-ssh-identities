#!/bin/sh
# Initialize loader framework by loading all loader functions
# This must be sourced first before using any loader functionality

# Get loader directory (POSIX-only; no bash/zsh introspection)
# Method 1: If LOADER_DIR env var is set, use it
if [ -n "${LOADER_DIR:-}" ]; then
    _LOADER_DIR="${LOADER_DIR}"
# Method 2: Check if init.sh exists in current directory
elif [ -f "./init.sh" ]; then
    _LOADER_DIR="$(pwd)"
elif [ -f "./_loader/init.sh" ]; then
    _LOADER_DIR="$(cd ./_loader && pwd)"
# Method 3: Search upwards for _loader directory
elif [ -f "../../_loader/init.sh" ]; then
    _LOADER_DIR="$(cd ../../_loader && pwd)"
elif [ -f "../_loader/init.sh" ]; then
    _LOADER_DIR="$(cd ../_loader && pwd)"
elif [ -f "./_loader/init.sh" ]; then
    _LOADER_DIR="$(cd ./_loader && pwd)"
# Method 4: Try to extract from $_ (last argument, may contain source path in some shells)
elif [ -n "${_:-}" ] && [ -f "${_}" ]; then
    _LOADER_DIR="$(cd "$(dirname "${_}")" && pwd)"
# Method 5: Absolute last resort - assume we're in the loader directory
else
    _LOADER_DIR="$(pwd)"
    # Warn user if constants.sh not found
    if [ ! -f "${_LOADER_DIR}/constants.sh" ]; then
        printf "Warning: Could not auto-detect loader directory. Set LOADER_DIR=/path/to/_loader before sourcing.\n" >&2
    fi
fi

# Source constants first (no dependencies)
. "${_LOADER_DIR}/constants.sh"

# Source internal error handler (depends on constants)
. "${_LOADER_DIR}/_loader_error.sh"

# Source tracking functions (depend on constants)
. "${_LOADER_DIR}/loader_is_loaded.sh"
. "${_LOADER_DIR}/loader_mark_loaded.sh"

# Source dependency extraction (depends on constants, _loader_error)
. "${_LOADER_DIR}/loader_get_dependencies.sh"

# Source path resolution (depends on constants, _loader_error)
. "${_LOADER_DIR}/loader_resolve_path.sh"

# Source file sourcing (depends on constants, _loader_error, loader_mark_loaded)
. "${_LOADER_DIR}/loader_source_file.sh"

# Source main loading functions (depend on above)
. "${_LOADER_DIR}/loader_load_function.sh"
. "${_LOADER_DIR}/loader_load_dir.sh"

# Source utility functions
. "${_LOADER_DIR}/loader_set_mode.sh"
. "${_LOADER_DIR}/loader_list_loaded.sh"
. "${_LOADER_DIR}/loader_reset.sh"

# Source library runtime helpers (depend on all above)
. "${_LOADER_DIR}/loader_detect_lib_dir.sh"
. "${_LOADER_DIR}/loader_auto_load_constants.sh"
. "${_LOADER_DIR}/loader_create_library.sh"

# Note: Build-time compilation functions have been moved to _build/
# These are no longer loaded at runtime:
#   - loader_parse_manifest_config.sh
#   - loader_compile_library.sh
#   - loader_recompile_all.sh
#   - loader_create_master_manifest.sh
#   - loader_compile_master.sh
# Build scripts should source these explicitly from _build/ as needed.

# Mark loader framework as initialized
_LOADER_FRAMEWORK_INITIALIZED=1
export _LOADER_FRAMEWORK_INITIALIZED
