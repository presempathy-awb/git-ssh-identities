#!/bin/sh
# Reset loader state (useful for testing)
# Dependencies: constants.sh

# Usage: loader_reset
loader_reset() {
    _LOADER_LOADED_FUNCTIONS=""
    _LOADER_ERROR_MODE=0
}
