#!/bin/sh
# List all loaded functions
# Dependencies: constants.sh

# Usage: loader_list_loaded
loader_list_loaded() {
    if [ -z "${_LOADER_LOADED_FUNCTIONS}" ]; then
        printf "No functions loaded\n"
        return 0
    fi
    
    printf "Loaded functions:\n"
    printf "%s\n" "${_LOADER_LOADED_FUNCTIONS}" | tr ' ' '\n' | grep -v '^$' | sort | while IFS= read -r _func; do
        printf "  %s\n" "${_func}"
    done
}
