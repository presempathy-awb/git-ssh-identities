#!/bin/sh
# Mark a function/file as loaded
# Dependencies: constants.sh, loader_is_loaded.sh

# Usage: loader_mark_loaded <name>
loader_mark_loaded() {
    _name="$1"
    [ -z "${_name}" ] && return 1
    
    # Only add if not already present
    if ! loader_is_loaded "${_name}"; then
        _LOADER_LOADED_FUNCTIONS="${_LOADER_LOADED_FUNCTIONS} ${_name}"
    fi
    return 0
}
