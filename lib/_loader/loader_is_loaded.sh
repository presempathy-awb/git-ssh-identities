#!/bin/sh
# Check if a function/file is already loaded
# Dependencies: constants.sh

# Usage: loader_is_loaded <name>
# Returns: 0 if loaded, 1 if not
loader_is_loaded() {
    _name="$1"
    [ -z "${_name}" ] && return 1
    
    case " ${_LOADER_LOADED_FUNCTIONS} " in
        *" ${_name} "*) return 0 ;;
        *) return 1 ;;
    esac
}
