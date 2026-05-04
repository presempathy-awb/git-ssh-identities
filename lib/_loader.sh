#!/bin/sh
# Master library loader - Load functions from any library
# Usage: . /path/to/lib/_loader.sh && load_lib_function "library/function"

# Detect lib directory (POSIX-only)
if [ -n "${LIB_DIR:-}" ]; then
    _LIB_DIR="${LIB_DIR}"
else
    _LIB_DIR="$(pwd)"
fi

# Initialize loader framework
if [ -z "${_LOADER_FRAMEWORK_INITIALIZED}" ]; then
    if [ -f "${_LIB_DIR}/_loader/init.sh" ]; then
        . "${_LIB_DIR}/_loader/init.sh"
    else
        printf "Error: Loader framework not found\n" >&2
        return 1
    fi
fi

# Load function using library/function notation
load_lib_function() {
    _lib_func="${1:?Usage: load_lib_function library/function}"
    _lib="${_lib_func%%/*}"
    _func="${_lib_func#*/}"
    
    [ "${_lib}" = "${_lib_func}" ] && {
        printf "Error: Use library/function notation (e.g., 'core/colors')\n" >&2
        return 1
    }
    
    # Check if library loader exists for this library
    _lib_manifest="${_LIB_DIR}/${_lib}/_manifest.txt"
    if [ ! -f "${_lib_manifest}" ]; then
        printf "Error: Library '%s' not found\n" "${_lib}" >&2
        return 1
    fi
    
    # Create library functions if not already created
    if ! command -v "load_${_lib}" >/dev/null 2>&1; then
        loader_create_library "${_lib}" "${_LIB_DIR}/${_lib}" "${_lib_manifest}" ""
    fi
    
    # Load the specific function
    "load_${_lib}" "${_func}"
}

# Load multiple functions
load_lib_functions() {
    for _func_spec in "$@"; do
        load_lib_function "${_func_spec}" || return 1
    done
}

# List all available libraries
list_lib_libraries() {
    for _lib_dir in "${_LIB_DIR}"/*; do
        [ ! -d "${_lib_dir}" ] && continue
        _lib_name="$(basename "${_lib_dir}")"
        [ "${_lib_name}" = "_loader" ] && continue
        [ -f "${_lib_dir}/_loader.sh" ] && printf "%s\n" "${_lib_name}"
    done
}

export _LIB_DIR
