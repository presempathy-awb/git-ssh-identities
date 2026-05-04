#!/bin/sh
# lib/string/to_upper.sh - Convert string to uppercase (POSIX-compliant)
# Sourced by git-setup.sh

# Convert string to uppercase
# Usage: upper=$(_gs_to_upper "string")
_gs_to_upper() {
	echo "$1" | tr '[:lower:]' '[:upper:]'
}
