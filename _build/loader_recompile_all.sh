#!/bin/sh
# Recompile all libraries that have been loaded
# Searches for loaded libraries and regenerates their compiled versions
#
# Usage: loader_recompile_all
# Example:
#   . lib/core/_loader.sh
#   . lib/ssh/_loader.sh
#   loader_recompile_all  # Recompiles both core and ssh

loader_recompile_all() {
    _recompile_count=0
    _recompile_failed=0
    
    printf "Searching for loaded libraries to recompile...\n"
    
    # Check for common library compile functions
    # These are created by loader_create_library
    for _lib_name in core ssh git github utils; do
        # Check if compile function exists for this library
        if command -v "compile_${_lib_name}" >/dev/null 2>&1; then
            printf "Recompiling %s library...\n" "${_lib_name}"
            if "compile_${_lib_name}"; then
                _recompile_count=$((_recompile_count + 1))
            else
                _recompile_failed=$((_recompile_failed + 1))
                printf "Failed to recompile %s library\n" "${_lib_name}" >&2
            fi
        fi
    done
    
    # Summary
    if [ "${_recompile_count}" -eq 0 ] && [ "${_recompile_failed}" -eq 0 ]; then
        printf "No libraries found to recompile. Load libraries first.\n"
        return 1
    fi
    
    printf "\nRecompilation complete: %d succeeded, %d failed\n" "${_recompile_count}" "${_recompile_failed}"
    
    if [ "${_recompile_failed}" -gt 0 ]; then
        return 1
    fi
    
    return 0
}
