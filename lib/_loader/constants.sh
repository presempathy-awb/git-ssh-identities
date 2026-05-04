#!/bin/sh
# Loader framework constants
# No dependencies

# Error handling modes
LOADER_MODE_STRICT=0    # Exit on any error (default)
LOADER_MODE_LENIENT=1   # Log errors but continue
LOADER_MODE_SILENT=2    # Suppress error messages entirely

# Default mode (can be overridden by setting before sourcing)
_LOADER_ERROR_MODE="${_LOADER_ERROR_MODE:-0}"

# Auto-load configuration
# Set to 1 (default) to auto-load libraries when sourced
# Set to 0 to require explicit load_* calls
LOADER_AUTO_LOAD_DEFAULT="${LOADER_AUTO_LOAD_DEFAULT:-1}"

# Compiled library configuration
# Set to 1 (default) to use compiled single-file version if available
# Set to 0 to always load individual files
LOADER_USE_COMPILED="${LOADER_USE_COMPILED:-1}"

# Compiled library filename suffix
LOADER_COMPILED_SUFFIX=".compiled.sh"

# Auto-load constants configuration
# Set to 1 (default) to auto-load constants files from invocation/parent/lib dirs
# Set to 0 to disable automatic constants loading
LOADER_AUTO_LOAD_CONSTANTS="${LOADER_AUTO_LOAD_CONSTANTS:-1}"

# Constants sync configuration
# Set to 1 to enable syncing constants between multiple found files
# Set to 0 (default) to only load first found file
LOADER_CONSTANTS_SYNC="${LOADER_CONSTANTS_SYNC:-0}"

# Constants sync direction when multiple files found
# "inner-to-outer" - Library constants overwrite parent/invocation (default)
# "outer-to-inner" - Invocation/parent constants overwrite library
# "ask" - Prompt user for direction
LOADER_CONSTANTS_SYNC_DIRECTION="${LOADER_CONSTANTS_SYNC_DIRECTION:-inner-to-outer}"

# Constants filename (can be overridden)
# Default searches for _constants.sh then constants.sh
LOADER_CONSTANTS_FILENAME="${LOADER_CONSTANTS_FILENAME:-_constants.sh constants.sh}"

# Loaded function tracking (global across all libraries)
_LOADER_LOADED_FUNCTIONS="${_LOADER_LOADED_FUNCTIONS:-}"

# Export mode constants for compatibility
export LOADER_MODE_STRICT LOADER_MODE_LENIENT LOADER_MODE_SILENT
export LOADER_AUTO_LOAD_DEFAULT LOADER_USE_COMPILED LOADER_COMPILED_SUFFIX
export LOADER_AUTO_LOAD_CONSTANTS LOADER_CONSTANTS_SYNC
export LOADER_CONSTANTS_SYNC_DIRECTION LOADER_CONSTANTS_FILENAME
