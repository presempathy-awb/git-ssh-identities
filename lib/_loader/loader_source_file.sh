#!/bin/sh
# Source a file with error handling
# Dependencies: constants.sh, _loader_error.sh, loader_mark_loaded.sh

# Usage: loader_source_file <file_path> [function_name]
# If function_name provided, marks it as loaded after sourcing
loader_source_file() {
    _file="$1"
    _name="$2"
    
    [ -z "${_file}" ] && {
        _loader_error "loader_source_file: file path required" 1
        return 1
    }
    
    [ ! -f "${_file}" ] && {
        _loader_error "loader_source_file: file not found: ${_file}" 1
        return 1
    }
    
    # Source the file
    # shellcheck disable=SC1090
    . "${_file}" || {
        _loader_error "loader_source_file: failed to source: ${_file}" 1
        return 1
    }
    
    # Mark as loaded if name provided
    if [ -n "${_name}" ]; then
        loader_mark_loaded "${_name}"
    fi
    
    return 0
}
