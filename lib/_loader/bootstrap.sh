#!/bin/sh
# Standalone bootstrap for library loaders - POSIX compliant
# This must work WITHOUT the framework being loaded yet
#
# Usage: . /path/to/bootstrap.sh
# Auto-detects library name from directory structure
#
# This script:
# 1. Detects library directory (where _loader.sh is being sourced from)
# 2. Auto-detects library name from directory path
# 3. Finds and initializes loader framework
# 4. Creates library-specific functions (load_*, list_*, compile_*)
# 5. Handles auto-load based on configuration

# Detect library directory (POSIX-only)
# When sourcing from a different working directory, set BOOTSTRAP_LIB_DIR=/path/to/library first.
if [ -n "${BOOTSTRAP_LIB_DIR:-}" ]; then
    _bootstrap_lib_dir="${BOOTSTRAP_LIB_DIR}"
else
    _bootstrap_lib_dir="$(pwd)"
fi

# Auto-detect library name from directory path (last component)
_bootstrap_lib_name="$(basename "${_bootstrap_lib_dir}")"

# Find framework directory (assume it's ../_loader relative to library)
_bootstrap_fw_dir="${_bootstrap_lib_dir}/../_loader"

# Initialize framework if not already done
if [ -z "${_LOADER_FRAMEWORK_INITIALIZED}" ]; then
    if [ ! -f "${_bootstrap_fw_dir}/init.sh" ]; then
        printf "Error: Loader framework not found at: %s\n" "${_bootstrap_fw_dir}" >&2
        return 1
    fi
    . "${_bootstrap_fw_dir}/init.sh"
fi

# Build manifest path (always use _manifest.txt)
_bootstrap_manifest_path="${_bootstrap_lib_dir}/_manifest.txt"

# Create library-specific functions using framework (no signature check)
loader_create_library "${_bootstrap_lib_name}" "${_bootstrap_lib_dir}" "${_bootstrap_manifest_path}" ""

# Handle auto-load based on configuration
_bootstrap_no_auto_var="${_bootstrap_lib_name}_NO_AUTO_LOAD"
_bootstrap_no_auto_var=$(echo "${_bootstrap_no_auto_var}" | tr '[:lower:]' '[:upper:]')
eval "_bootstrap_no_auto=\${${_bootstrap_no_auto_var}:-0}"

if [ "${_bootstrap_no_auto}" != "1" ] && [ "${LOADER_AUTO_LOAD_DEFAULT}" = "1" ]; then
    # Call the dynamically created load function
    eval "load_${_bootstrap_lib_name}"
fi

# Clean up bootstrap variables
unset _bootstrap_lib_name _bootstrap_lib_dir _bootstrap_fw_dir
unset _bootstrap_manifest_path _bootstrap_no_auto_var _bootstrap_no_auto
