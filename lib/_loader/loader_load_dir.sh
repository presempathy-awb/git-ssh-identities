#!/bin/sh
# Load all files in a directory
# Dependencies: constants.sh, _loader_error.sh, loader_source_file.sh

# Usage: loader_load_dir <directory> [recursive]
# recursive: 0 (default) = top-level only, 1 = include subdirectories
loader_load_dir() {
    _dir="$1"
    _recursive="${2:-0}"
    
    [ -z "${_dir}" ] && {
        _loader_error "loader_load_dir: directory required" 1
        return 1
    }
    
    [ ! -d "${_dir}" ] && {
        _loader_error "loader_load_dir: directory not found: ${_dir}" 1
        return 1
    }
    
    if [ "${_recursive}" = "1" ]; then
        # Recursive: find all .sh files (skip files starting with _)
        # Avoid subshell from pipe by using command substitution
        _files=$(find "${_dir}" -type f -name "*.sh" ! -name "_*.sh" ! -path "*/\_loader/*" 2>/dev/null | sort)
        _old_ifs="${IFS}"
        IFS='
'
        for _file in ${_files}; do
            IFS="${_old_ifs}"
            # Extract relative name for tracking
            _name=$(basename "${_file}" .sh)
            loader_source_file "${_file}" "${_name}" || return 1
        done
        IFS="${_old_ifs}"
    else
        # Non-recursive: only direct children (skip files starting with _)
        for _file in "${_dir}"/*.sh; do
            [ -f "${_file}" ] || continue
            _basename=$(basename "${_file}")
            case "${_basename}" in
                _*) continue ;;
            esac
            
            _name=$(basename "${_file}" .sh)
            loader_source_file "${_file}" "${_name}" || return 1
        done
    fi
    
    return 0
}
