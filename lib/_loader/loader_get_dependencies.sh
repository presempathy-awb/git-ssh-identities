#!/bin/sh
# Extract dependencies from a function file or manifest
# Dependencies: constants.sh, _loader_error.sh

# Usage: loader_get_dependencies <file_path> [manifest_path]
# If manifest_path provided, reads from manifest instead of file header
# Returns: Space-separated list of dependency names (one per line for pipe processing)
loader_get_dependencies() {
    _file="$1"
    _manifest="$2"
    
    [ -z "${_file}" ] && {
        _loader_error "loader_get_dependencies: file path required" 0
        return 1
    }
    
    # If manifest provided, read from manifest
    if [ -n "${_manifest}" ] && [ -f "${_manifest}" ]; then
        # Extract function name from file path
        _func_name=$(basename "${_file}" .sh)
        
        # Find dependencies in manifest
        # Format: function_name: dep1 dep2 dep3
        grep "^${_func_name}:" "${_manifest}" 2>/dev/null | \
            sed "s/^${_func_name}:[[:space:]]*//" | \
            tr ' ' '\n' | \
            grep -v '^$'
        return 0
    fi
    
    # Fallback: read from file header
    [ ! -f "${_file}" ] && {
        _loader_error "loader_get_dependencies: file not found: ${_file}" 0
        return 1
    }
    
    # Extract dependencies from header comment
    # Format: # Dependencies: file1.sh, file2.sh, dir/file3.sh
    grep '^# Dependencies:' "${_file}" 2>/dev/null | \
        sed 's/^# Dependencies: //' | \
        tr ',' '\n' | \
        sed 's/^[[:space:]]*//;s/[[:space:]]*$//' | \
        grep -v '^$'
}
