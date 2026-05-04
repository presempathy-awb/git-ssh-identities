#!/bin/sh
# Auto-load and optionally sync constants files from various locations
# Searches in order: invocation dir -> library parent -> library dir
#
# Usage: loader_auto_load_constants <lib_dir>
# Example: loader_auto_load_constants "/path/to/lib/core"

loader_auto_load_constants() {
    _const_lib_dir="$1"
    
    if [ -z "${_const_lib_dir}" ]; then
        _loader_error "loader_auto_load_constants: library directory required"
        return 1
    fi
    
    # Skip if disabled
    if [ "${LOADER_AUTO_LOAD_CONSTANTS}" = "0" ]; then
        return 0
    fi
    
    # Parse configurable filenames
    _const_files="${LOADER_CONSTANTS_FILENAME}"
    
    # Search locations
    _const_invocation_dir="${PWD}"
    _const_parent_dir="$(cd "${_const_lib_dir}/.." && pwd)"
    _const_lib_dir_abs="${_const_lib_dir}"
    
    # Find all constants files
    _found_invocation=""
    _found_parent=""
    _found_lib=""
    
    # Search invocation directory
    for _const_file in ${_const_files}; do
        if [ -f "${_const_invocation_dir}/${_const_file}" ]; then
            _found_invocation="${_const_invocation_dir}/${_const_file}"
            break
        fi
    done
    
    # Search parent directory
    for _const_file in ${_const_files}; do
        if [ -f "${_const_parent_dir}/${_const_file}" ]; then
            _found_parent="${_const_parent_dir}/${_const_file}"
            break
        fi
    done
    
    # Search library directory
    for _const_file in ${_const_files}; do
        if [ -f "${_const_lib_dir_abs}/${_const_file}" ]; then
            _found_lib="${_const_lib_dir_abs}/${_const_file}"
            break
        fi
    done
    
    # Count found files
    _found_count=0
    [ -n "${_found_invocation}" ] && _found_count=$((_found_count + 1))
    [ -n "${_found_parent}" ] && _found_count=$((_found_count + 1))
    [ -n "${_found_lib}" ] && _found_count=$((_found_count + 1))
    
    # No constants file found (not an error)
    if [ "${_found_count}" -eq 0 ]; then
        return 0
    fi
    
    # Single file found - just load it
    if [ "${_found_count}" -eq 1 ]; then
        if [ -n "${_found_invocation}" ]; then
            . "${_found_invocation}"
        elif [ -n "${_found_parent}" ]; then
            . "${_found_parent}"
        else
            . "${_found_lib}"
        fi
        return 0
    fi
    
    # Multiple files found
    if [ "${LOADER_CONSTANTS_SYNC}" = "1" ]; then
        # Sync mode enabled - load all and potentially sync
        _sync_direction="${LOADER_CONSTANTS_SYNC_DIRECTION}"
        
        # Ask user if configured
        if [ "${_sync_direction}" = "ask" ]; then
            printf "Multiple constants files found:\n" >&2
            [ -n "${_found_invocation}" ] && printf "  - %s (invocation)\n" "${_found_invocation}" >&2
            [ -n "${_found_parent}" ] && printf "  - %s (parent)\n" "${_found_parent}" >&2
            [ -n "${_found_lib}" ] && printf "  - %s (library)\n" "${_found_lib}" >&2
            printf "Sync direction? [inner-to-outer/outer-to-inner]: " >&2
            read -r _user_direction
            case "${_user_direction}" in
                outer-to-inner|o2i) _sync_direction="outer-to-inner" ;;
                *) _sync_direction="inner-to-outer" ;;
            esac
        fi
        
        # Load in appropriate order based on sync direction
        if [ "${_sync_direction}" = "outer-to-inner" ]; then
            # Invocation overrides parent overrides library
            [ -n "${_found_lib}" ] && . "${_found_lib}"
            [ -n "${_found_parent}" ] && . "${_found_parent}"
            [ -n "${_found_invocation}" ] && . "${_found_invocation}"
        else
            # inner-to-outer: Library overrides parent overrides invocation
            [ -n "${_found_invocation}" ] && . "${_found_invocation}"
            [ -n "${_found_parent}" ] && . "${_found_parent}"
            [ -n "${_found_lib}" ] && . "${_found_lib}"
        fi
    else
        # Sync disabled - use first found (priority order)
        if [ -n "${_found_invocation}" ]; then
            . "${_found_invocation}"
        elif [ -n "${_found_parent}" ]; then
            . "${_found_parent}"
        else
            . "${_found_lib}"
        fi
    fi
    
    return 0
}
