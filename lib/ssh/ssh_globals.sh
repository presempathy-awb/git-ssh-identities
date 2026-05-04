#!/bin/sh
# lib/ssh/ssh_globals.sh - SSH global variables (POSIX-compliant)
# Sourced by git-setup.sh

# Storage for discovered keys (temp files used as POSIX alternative to arrays)
# These are populated by _gs_discover_existing_keys
GS_EXISTING_KEYS_FILE=""
GS_KEY_INFO_FILE=""
