#!/bin/sh
# Detect library directory when sourced
# Handles bash, zsh, and POSIX shells with multiple fallback methods
#
# Usage: loader_detect_lib_dir <env_var_name> <signature_file> <lib_name>
# Example: loader_detect_lib_dir "CORE_LIB_DIR" "colors.sh" "core"
#
# Returns: Library directory path (prints to stdout)

loader_detect_lib_dir() {
    _env_var="$1"
    _signature_file="$2"
    _lib_name="$3"
    _detected_dir=""
    
    if [ -z "${_env_var}" ] || [ -z "${_signature_file}" ] || [ -z "${_lib_name}" ]; then
        printf "Error: loader_detect_lib_dir requires env_var, signature_file, and lib_name\n" >&2
        return 1
    fi
    
    # POSIX detection only (avoid bash/zsh-specific introspection).
    # Method 1: If env var set, use it
    eval "_env_value=\${${_env_var}:-}"
    if [ -n "${_env_value}" ]; then
        _detected_dir="${_env_value}"
    # Method 2: Check signature file in current directory
    elif [ -f "./${_signature_file}" ] && [ -f "./_manifest.txt" ]; then
        _detected_dir="$(pwd)"
    # Method 3: Try $_ variable (may contain source path in some shells)
    elif [ -n "${_:-}" ] && [ -f "${_}" ]; then
        _detected_dir="$(cd "$(dirname "${_}")" && pwd)"
    # Method 4: Search for library directory relative to current
    elif [ -d "./${_lib_name}" ] && [ -f "./${_lib_name}/${_signature_file}" ]; then
        _detected_dir="$(cd "./${_lib_name}" && pwd)"
    elif [ -d "../${_lib_name}" ] && [ -f "../${_lib_name}/${_signature_file}" ]; then
        _detected_dir="$(cd "../${_lib_name}" && pwd)"
    # Method 5: Last resort - current directory with warning
    else
        _detected_dir="$(pwd)"
        if [ ! -f "${_detected_dir}/${_signature_file}" ]; then
            printf "Warning: Could not auto-detect %s library directory. Set %s=/path/to/%s before sourcing.\n" "${_lib_name}" "${_env_var}" "${_lib_name}" >&2
        fi
    fi
    
    # Output the detected directory
    printf "%s" "${_detected_dir}"
    return 0
}
