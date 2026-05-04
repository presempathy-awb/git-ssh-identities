#!/bin/sh
# Resolve a function name to its file path
# Dependencies: constants.sh, _loader_error.sh

# Usage: loader_resolve_path <lib_dir> <function_name>
# Returns: Full path to function file (stdout)
loader_resolve_path() {
    _lib_dir="$1"
    _func="$2"
    
    [ -z "${_lib_dir}" ] && {
        _loader_error "loader_resolve_path: library directory required" 1
        return 1
    }
    
    [ -z "${_func}" ] && {
        _loader_error "loader_resolve_path: function name required" 1
        return 1
    }
    
    [ ! -d "${_lib_dir}" ] && {
        _loader_error "loader_resolve_path: directory not found: ${_lib_dir}" 1
        return 1
    }
    
    # Strip .sh extension if present
    _func_clean="${_func%.sh}"
    
    # Try direct path first (could be subdir/function)
    _direct="${_lib_dir}/${_func_clean}.sh"
    if [ -f "${_direct}" ]; then
        printf "%s" "${_direct}"
        return 0
    fi
    
    # Try searching subdirectories (skip _loader dir)
    _found=$(find "${_lib_dir}" -type f -name "${_func_clean}.sh" ! -path "*/\_loader/*" 2>/dev/null | head -n 1)
    if [ -n "${_found}" ]; then
        printf "%s" "${_found}"
        return 0
    fi
    
    _loader_error "loader_resolve_path: function file not found: ${_func_clean}.sh in ${_lib_dir}" 1
    return 1
}
