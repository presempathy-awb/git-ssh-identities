#!/bin/sh
# Set loader error handling mode
# Dependencies: constants.sh

# Usage: loader_set_mode <mode>
# Modes: 0|strict (exit on error), 1|lenient (log but continue), 2|silent (suppress errors)
loader_set_mode() {
    _mode="$1"
    
    case "${_mode}" in
        0|strict|STRICT)
            _LOADER_ERROR_MODE=0
            ;;
        1|lenient|LENIENT)
            _LOADER_ERROR_MODE=1
            ;;
        2|silent|SILENT)
            _LOADER_ERROR_MODE=2
            ;;
        *)
            printf "Error: Invalid loader mode '%s'. Use 0|strict, 1|lenient, or 2|silent\n" "${_mode}" >&2
            return 1
            ;;
    esac
    return 0
}
