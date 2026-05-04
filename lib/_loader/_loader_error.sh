#!/bin/sh
# Internal error handler for loader framework
# Dependencies: constants.sh

# Usage: _loader_error <message> [fatal]
# fatal: 0=warning (default), 1=fatal error
_loader_error() {
    _msg="$1"
    _fatal="${2:-0}"
    
    # Silent mode: suppress all output
    [ "${_LOADER_ERROR_MODE}" = "2" ] && return 0
    
    # Output error message
    printf "Loader Error: %s\n" "${_msg}" >&2
    
    # Strict mode: exit on fatal errors
    if [ "${_LOADER_ERROR_MODE}" = "0" ] && [ "${_fatal}" = "1" ]; then
        exit 1
    fi
    
    return 1
}
